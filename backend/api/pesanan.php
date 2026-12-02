<?php
// Pesanan pelanggan: buat, daftar, detail, status, riwayat
// SDD 7.1 Modul Pelanggan: Pemesanan, Status Pesanan, Riwayat Pesanan
require_once __DIR__ . '/../config/database.php';

$action = $_GET['action'] ?? '';
$data = body_json();

switch ($action) {
    case 'buat':
        // POST /api/pesanan.php?action=buat
        // body: {id_pelanggan, nama_penerima, kontak, alamat, metode_pengiriman, catatan?,
        //        items:[{id_produk, id_varian?, jumlah}]  ATAU  id_keranjang:[id,...]}
        require_fields($data, ['id_pelanggan', 'nama_penerima', 'kontak', 'alamat', 'metode_pengiriman']);
        $id_pelanggan = (int)$data['id_pelanggan'];
        $items = $data['items'] ?? [];
        if (!is_array($items) || empty($items)) {
            // Ambil isi keranjang dari id_keranjang yang dipilih pelanggan
            if (!empty($data['id_keranjang'])) {
                $keranjang_ids = array_map('intval', (array)$data['id_keranjang']);
                $ph = implode(',', array_fill(0, count($keranjang_ids), '?'));
                $types = str_repeat('i', count($keranjang_ids));
                $stmt = $conn->prepare("SELECT id_produk, id_varian, jumlah FROM keranjang WHERE id_pelanggan=? AND id_keranjang IN ($ph)");
                $stmt->bind_param('i' . $types, $id_pelanggan, ...$keranjang_ids);
                $stmt->execute();
                $items = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);
                $stmt->close();
            }
        }
        if (!is_array($items) || empty($items)) {
            json_response(['sukses' => false, 'pesan' => 'Keranjang masih kosong'], 400);
        }

        // Validasi stok ketersediaan produk & hitung total (rumus TH = H x J, SDD Bab 8)
        $total = 0;
        $detail = [];
        foreach ($items as $it) {
            $id_produk = (int)($it['id_produk'] ?? 0);
            $jumlah = (int)($it['jumlah'] ?? 0);
            if ($jumlah <= 0) json_response(['sukses' => false, 'pesan' => 'Jumlah harus lebih dari 0'], 400);

            $stmt = $conn->prepare("SELECT harga, status_tersedia FROM produk WHERE id_produk = ?");
            $stmt->bind_param('i', $id_produk);
            $stmt->execute();
            $p = $stmt->get_result()->fetch_assoc();
            $stmt->close();
            if (!$p) json_response(['sukses' => false, 'pesan' => "Produk $id_produk tidak ditemukan"], 404);
            if (!$p['status_tersedia']) json_response(['sukses' => false, 'pesan' => 'Ada produk yang sedang tidak tersedia'], 400);

            $subtotal = (float)$p['harga'] * $jumlah;
            $total += $subtotal;
            $detail[] = [
                'id_produk' => $id_produk,
                'id_varian' => isset($it['id_varian']) && $it['id_varian'] !== null && $it['id_varian'] !== '' ? (int)$it['id_varian'] : null,
                'jumlah' => $jumlah,
                'harga_saat_pesan' => (float)$p['harga'],
            ];
        }

        // Batas waktu pembayaran 24 jam (SRS 7.3)
        $no_pesanan = buat_nomor_pesanan($conn);
        $batas = date('Y-m-d H:i:s', strtotime('+24 hours'));
        $status = 'Menunggu Pembayaran';
        $metode = $data['metode_pengiriman'];
        $catatan = $data['catatan'] ?? '';

        $stmt = $conn->prepare("INSERT INTO pesanan (no_pesanan, id_pelanggan, nama_penerima, kontak_pelanggan, alamat_pengiriman, metode_pengiriman, catatan, total_pesanan, batas_pembayaran, status_pesanan)
                                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)");
        $stmt->bind_param('sisssssdss', $no_pesanan, $id_pelanggan, $data['nama_penerima'], $data['kontak'], $data['alamat'], $metode, $catatan, $total, $batas, $status);
        $stmt->execute();
        $stmt->close();

        $stmt = $conn->prepare("INSERT INTO detail_pesanan (no_pesanan, id_produk, id_varian, jumlah, harga_saat_pesan) VALUES (?, ?, ?, ?, ?)");
        foreach ($detail as $d) {
            $idv = $d['id_varian'];
            $stmt->bind_param('siiid', $no_pesanan, $d['id_produk'], $idv, $d['jumlah'], $d['harga_saat_pesan']);
            $stmt->execute();
        }
        $stmt->close();

        // Kosongkan item keranjang yang dipesan (jika berasal dari keranjang)
        if (!empty($data['id_keranjang'])) {
            $ids = array_map('intval', (array)$data['id_keranjang']);
            $placeholders = implode(',', array_fill(0, count($ids), '?'));
            $types = str_repeat('i', count($ids) + 1);
            $params = [$id_pelanggan, ...$ids];
            $stmt = $conn->prepare("DELETE FROM keranjang WHERE id_pelanggan=? AND id_keranjang IN ($placeholders)");
            $stmt->bind_param($types, ...$params);
            $stmt->execute();
            $stmt->close();
        }

        tambah_notifikasi($conn, $id_pelanggan, $no_pesanan, "Pesanan $no_pesanan berhasil dibuat. Silakan lakukan pembayaran sebelum $batas.");

        json_response([
            'sukses' => true,
            'pesan' => 'Pesanan berhasil dibuat',
            'no_pesanan' => $no_pesanan,
            'total' => $total,
            'batas_pembayaran' => $batas,
            'rekening' => ['bank' => 'BCA', 'nomor' => '1234567890', 'atas_nama' => 'PT Elite Sigmatech Industri'],
        ], 201);

    case 'daftar':
        // GET /api/pesanan.php?action=daftar&id_pelanggan=N[&status=]
        $id = (int)($_GET['id_pelanggan'] ?? 0);
        $status = $_GET['status'] ?? '';
        $sql = "SELECT no_pesanan, tanggal_pesanan, total_pesanan, status_pesanan, metode_pengiriman, nomor_resi, batas_pembayaran
                FROM pesanan WHERE id_pelanggan = ?";
        $params = [$id]; $types = 'i';
        if ($status !== '' && $status !== 'Semua') {
            $sql .= " AND status_pesanan = ?";
            $params[] = $status; $types .= 's';
        }
        $sql .= " ORDER BY tanggal_pesanan DESC";
        $stmt = $conn->prepare($sql);
        $stmt->bind_param($types, ...$params);
        $stmt->execute();
        $rows = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);
        $stmt->close();

        // Item ringkas per pesanan, untuk kartu riwayat (thumbnail + jumlah).
        $peta_item = [];
        if (!empty($rows)) {
            $nomor = array_column($rows, 'no_pesanan');
            $ph = implode(',', array_fill(0, count($nomor), '?'));
            $types = str_repeat('s', count($nomor));
            $sql_item = "SELECT d.no_pesanan, d.jumlah, d.harga_saat_pesan,
                                pr.id_produk, pr.nama_produk, pr.gambar,
                                s.nama_subkategori, v.ukuran, v.warna_finishing
                         FROM detail_pesanan d
                         JOIN produk pr ON pr.id_produk = d.id_produk
                         JOIN subkategori s ON s.id_subkategori = pr.id_subkategori
                         LEFT JOIN varian_produk v ON v.id_varian = d.id_varian
                         WHERE d.no_pesanan IN ($ph)
                         ORDER BY d.id_detail ASC";
            $stmt = $conn->prepare($sql_item);
            $stmt->bind_param($types, ...$nomor);
            $stmt->execute();
            $items = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);
            $stmt->close();
            foreach ($items as $it) {
                $it['jumlah'] = (int)$it['jumlah'];
                $it['harga_saat_pesan'] = (float)$it['harga_saat_pesan'];
                $it['subtotal'] = $it['harga_saat_pesan'] * $it['jumlah'];
                $peta_item[$it['no_pesanan']][] = $it;
            }
        }

        foreach ($rows as &$r) {
            $r['total_pesanan'] = (float)$r['total_pesanan'];
            $r['jumlah_item'] = count($peta_item[$r['no_pesanan']] ?? []);
            $r['items'] = $peta_item[$r['no_pesanan']] ?? [];
        }
        unset($r);
        json_response(['sukses' => true, 'pesanan' => $rows]);

    case 'detail':
        // GET /api/pesanan.php?action=detail&no_pesanan=ESI-...&id_pelanggan=N
        $no = $_GET['no_pesanan'] ?? '';
        $id_pelanggan = (int)($_GET['id_pelanggan'] ?? 0);
        $stmt = $conn->prepare("SELECT p.*, pl.nama AS nama_pelanggan, pay.status_pembayaran, pay.bukti_pembayaran, pay.tanggal_upload, pay.waktu_verifikasi, pay.keterangan
                                FROM pesanan p
                                JOIN pelanggan pl ON pl.id_pelanggan = p.id_pelanggan
                                LEFT JOIN pembayaran pay ON pay.no_pesanan = p.no_pesanan
                                WHERE p.no_pesanan = ? AND p.id_pelanggan = ?");
        $stmt->bind_param('si', $no, $id_pelanggan);
        $stmt->execute();
        $row = $stmt->get_result()->fetch_assoc();
        $stmt->close();
        if (!$row) json_response(['sukses' => false, 'pesan' => 'Pesanan tidak ditemukan'], 404);

        $stmt = $conn->prepare("SELECT d.id_detail, d.jumlah, d.harga_saat_pesan,
                                       pr.id_produk, pr.nama_produk, pr.gambar, s.nama_subkategori, v.ukuran, v.warna_finishing
                                FROM detail_pesanan d
                                JOIN produk pr ON pr.id_produk = d.id_produk
                                JOIN subkategori s ON s.id_subkategori = pr.id_subkategori
                                LEFT JOIN varian_produk v ON v.id_varian = d.id_varian
                                WHERE d.no_pesanan = ?");
        $stmt->bind_param('s', $no);
        $stmt->execute();
        $items = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);
        $stmt->close();
        foreach ($items as &$it) $it['subtotal'] = (float)$it['harga_saat_pesan'] * (int)$it['jumlah'];

        $row['total_pesanan'] = (float)$row['total_pesanan'];
        json_response(['sukses' => true, 'pesanan' => $row, 'items' => $items]);

    case 'batalkan':
        // PUT /api/pesanan.php?action=batalkan&no_pesanan=...  body: {id_pelanggan}
        $no = $_GET['no_pesanan'] ?? '';
        require_fields($data, ['id_pelanggan']);
        $id = (int)$data['id_pelanggan'];
        $stmt = $conn->prepare("UPDATE pesanan SET status_pesanan='Dibatalkan' WHERE no_pesanan=? AND id_pelanggan=? AND status_pesanan='Menunggu Pembayaran'");
        $stmt->bind_param('si', $no, $id);
        $stmt->execute();
        $affected = $stmt->affected_rows;
        $stmt->close();
        if ($affected === 0) json_response(['sukses' => false, 'pesan' => 'Pesanan tidak dapat dibatalkan'], 400);
        tambah_notifikasi($conn, $id, $no, "Pesanan $no telah dibatalkan.");
        json_response(['sukses' => true, 'pesan' => 'Pesanan dibatalkan']);

    default:
        json_response(['sukses' => false, 'pesan' => 'Aksi tidak dikenal'], 404);
}
