<?php
// Admin: kelola pesanan, ubah status, verifikasi pembayaran, rekap bulanan
// SDD 7.1 Modul Admin: UC-18 sampai UC-21
require_once __DIR__ . '/../config/database.php';

$action = $_GET['action'] ?? '';
$data = body_json();

$STATUS_VALID = ['Menunggu Pembayaran', 'Diproses', 'Dikirim', 'Selesai', 'Dibatalkan'];

switch ($action) {
    case 'daftar':
        // GET /api/admin_pesanan.php?action=daftar[&status=][&q=]
        $status = $_GET['status'] ?? '';
        $q = trim($_GET['q'] ?? '');
        $sql = "SELECT p.*, pl.nama AS nama_pelanggan,
                       (SELECT COUNT(*) FROM pembayaran pay WHERE pay.no_pesanan = p.no_pesanan AND pay.status_pembayaran = 'Menunggu Verifikasi') AS ada_menunggu_verifikasi
                FROM pesanan p JOIN pelanggan pl ON pl.id_pelanggan = p.id_pelanggan WHERE 1=1";
        $params = []; $types = '';
        if ($status !== '' && $status !== 'Semua') {
            $sql .= " AND p.status_pesanan = ?";
            $params[] = $status; $types .= 's';
        }
        if ($q !== '') {
            $sql .= " AND (p.no_pesanan LIKE ? OR pl.nama LIKE ?)";
            $like = "%$q%";
            $params = [...$params, $like, $like]; $types .= 'ss';
        }
        $sql .= " ORDER BY p.tanggal_pesanan DESC";
        $stmt = $conn->prepare($sql);
        if ($params) $stmt->bind_param($types, ...$params);
        $stmt->execute();
        $rows = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);
        $stmt->close();
        foreach ($rows as &$r) $r['total_pesanan'] = (float)$r['total_pesanan'];
        json_response(['sukses' => true, 'pesanan' => $rows]);

    case 'detail':
        // GET /api/admin_pesanan.php?action=detail&no_pesanan=...
        $no = $_GET['no_pesanan'] ?? '';
        $stmt = $conn->prepare("SELECT p.*, pl.nama AS nama_pelanggan, pl.email, pl.no_telepon
                                FROM pesanan p JOIN pelanggan pl ON pl.id_pelanggan = p.id_pelanggan
                                WHERE p.no_pesanan = ?");
        $stmt->bind_param('s', $no);
        $stmt->execute();
        $row = $stmt->get_result()->fetch_assoc();
        $stmt->close();
        if (!$row) json_response(['sukses' => false, 'pesan' => 'Pesanan tidak ditemukan'], 404);

        $stmt = $conn->prepare("SELECT d.id_detail, d.jumlah, d.harga_saat_pesan,
                                       pr.id_produk, pr.nama_produk, pr.gambar, v.ukuran, v.warna_finishing
                                FROM detail_pesanan d
                                JOIN produk pr ON pr.id_produk = d.id_produk
                                LEFT JOIN varian_produk v ON v.id_varian = d.id_varian
                                WHERE d.no_pesanan = ?");
        $stmt->bind_param('s', $no);
        $stmt->execute();
        $items = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);
        $stmt->close();
        foreach ($items as &$it) $it['subtotal'] = (float)$it['harga_saat_pesan'] * (int)$it['jumlah'];

        $stmt = $conn->prepare("SELECT * FROM pembayaran WHERE no_pesanan = ? ORDER BY id_pembayaran DESC");
        $stmt->bind_param('s', $no);
        $stmt->execute();
        $pembayaran = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);
        $stmt->close();

        $row['total_pesanan'] = (float)$row['total_pesanan'];
        json_response(['sukses' => true, 'pesanan' => $row, 'items' => $items, 'pembayaran' => $pembayaran]);

    case 'status':
        // PUT /api/admin_pesanan.php?action=status&no_pesanan=...  body: {status_pesanan, id_admin, nomor_resi?}
        $no = $_GET['no_pesanan'] ?? '';
        require_fields($data, ['status_pesanan', 'id_admin']);
        $status = $data['status_pesanan'];
        if (!in_array($status, $STATUS_VALID)) {
            json_response(['sukses' => false, 'pesan' => 'Status pesanan tidak valid'], 400);
        }
        $id_admin = (int)$data['id_admin'];
        $resi = $data['nomor_resi'] ?? null;

        $stmt = $conn->prepare("UPDATE pesanan SET status_pesanan=?, id_admin=?, nomor_resi=COALESCE(?, nomor_resi) WHERE no_pesanan=?");
        $stmt->bind_param('siss', $status, $id_admin, $resi, $no);
        $stmt->execute();
        $affected = $stmt->affected_rows;
        $stmt->close();
        if ($affected === 0) json_response(['sukses' => false, 'pesan' => 'Pesanan tidak ditemukan'], 404);

        // Ambil id pelanggan untuk notifikasi
        $stmt = $conn->prepare("SELECT id_pelanggan FROM pesanan WHERE no_pesanan = ?");
        $stmt->bind_param('s', $no);
        $stmt->execute();
        $p = $stmt->get_result()->fetch_assoc();
        $stmt->close();
        if ($p) tambah_notifikasi($conn, (int)$p['id_pelanggan'], $no, "Status pesanan $no diperbarui menjadi $status.");

        json_response(['sukses' => true, 'pesan' => 'Status pesanan berhasil diperbarui']);

    // ===== VERIFIKASI PEMBAYARAN =====
    case 'pembayaran_menunggu':
        // GET /api/admin_pesanan.php?action=pembayaran_menunggu
        $sql = "SELECT pay.*, p.total_pesanan, p.id_pelanggan, pl.nama AS nama_pelanggan
                FROM pembayaran pay
                JOIN pesanan p ON p.no_pesanan = pay.no_pesanan
                JOIN pelanggan pl ON pl.id_pelanggan = p.id_pelanggan
                WHERE pay.status_pembayaran = 'Menunggu Verifikasi'
                ORDER BY pay.tanggal_upload ASC";
        $rows = $conn->query($sql)->fetch_all(MYSQLI_ASSOC);
        foreach ($rows as &$r) $r['total_pesanan'] = (float)$r['total_pesanan'];
        json_response(['sukses' => true, 'pembayaran' => $rows]);

    case 'konfirmasi_pembayaran':
        // PUT /api/admin_pesanan.php?action=konfirmasi_pembayaran&id_pembayaran=N  body: {id_admin}
        $id = (int)($_GET['id_pembayaran'] ?? 0);
        require_fields($data, ['id_admin']);
        $id_admin = (int)$data['id_admin'];
        $now = date('Y-m-d H:i:s');

        $stmt = $conn->prepare("UPDATE pembayaran SET status_pembayaran='Terkonfirmasi', id_admin_verifikator=?, waktu_verifikasi=? WHERE id_pembayaran=? AND status_pembayaran='Menunggu Verifikasi'");
        $stmt->bind_param('isi', $id_admin, $now, $id);
        $stmt->execute();
        $affected = $stmt->affected_rows;
        $stmt->close();
        if ($affected === 0) json_response(['sukses' => false, 'pesan' => 'Pembayaran tidak ditemukan atau sudah diverifikasi'], 404);

        // Ambil no_pesanan & id pelanggan, lalu perbarui status pesanan + notifikasi
        $stmt = $conn->prepare("SELECT pay.no_pesanan, p.id_pelanggan FROM pembayaran pay JOIN pesanan p ON p.no_pesanan = pay.no_pesanan WHERE pay.id_pembayaran = ?");
        $stmt->bind_param('i', $id);
        $stmt->execute();
        $p = $stmt->get_result()->fetch_assoc();
        $stmt->close();

        if ($p) {
            $no = $p['no_pesanan'];
            $stmt = $conn->prepare("UPDATE pesanan SET status_pesanan='Diproses', id_admin=? WHERE no_pesanan=? AND status_pesanan='Menunggu Pembayaran'");
            $stmt->bind_param('is', $id_admin, $no);
            $stmt->execute();
            $stmt->close();
            tambah_notifikasi($conn, (int)$p['id_pelanggan'], $no, "Pembayaran pesanan $no telah dikonfirmasi. Pesanan sedang diproses.");
        }
        json_response(['sukses' => true, 'pesan' => 'Pembayaran berhasil diverifikasi']);

    case 'tolak_pembayaran':
        // PUT /api/admin_pesanan.php?action=tolak_pembayaran&id_pembayaran=N  body: {id_admin, keterangan}
        $id = (int)($_GET['id_pembayaran'] ?? 0);
        require_fields($data, ['id_admin', 'keterangan']);
        if (trim($data['keterangan']) === '') {
            json_response(['sukses' => false, 'pesan' => 'Alasan penolakan wajib diisi'], 400);
        }
        $id_admin = (int)$data['id_admin'];
        $now = date('Y-m-d H:i:s');
        $ket = $data['keterangan'];

        $stmt = $conn->prepare("UPDATE pembayaran SET status_pembayaran='Ditolak', id_admin_verifikator=?, waktu_verifikasi=?, keterangan=? WHERE id_pembayaran=? AND status_pembayaran='Menunggu Verifikasi'");
        $stmt->bind_param('issi', $id_admin, $now, $ket, $id);
        $stmt->execute();
        $affected = $stmt->affected_rows;
        $stmt->close();
        if ($affected === 0) json_response(['sukses' => false, 'pesan' => 'Pembayaran tidak ditemukan atau sudah diverifikasi'], 404);

        $stmt = $conn->prepare("SELECT pay.no_pesanan, p.id_pelanggan FROM pembayaran pay JOIN pesanan p ON p.no_pesanan = pay.no_pesanan WHERE pay.id_pembayaran = ?");
        $stmt->bind_param('i', $id);
        $stmt->execute();
        $p = $stmt->get_result()->fetch_assoc();
        $stmt->close();
        if ($p) tambah_notifikasi($conn, (int)$p['id_pelanggan'], $p['no_pesanan'], "Pembayaran pesanan {$p['no_pesanan']} ditolak. Alasan: $ket");

        json_response(['sukses' => true, 'pesan' => 'Pembayaran ditolak']);

    // ===== REKAP PESANAN BULANAN (UC-21) =====
    case 'rekap':
        // GET /api/admin_pesanan.php?action=rekap&bulan=11&tahun=2026
        $bulan = (int)($_GET['bulan'] ?? date('n'));
        $tahun = (int)($_GET['tahun'] ?? date('Y'));
        if ($bulan < 1 || $bulan > 12) json_response(['sukses' => false, 'pesan' => 'Bulan tidak valid'], 400);

        $stmt = $conn->prepare("SELECT COUNT(*) AS jumlah_pesanan, COALESCE(SUM(total_pesanan),0) AS total_transaksi
                                FROM pesanan WHERE MONTH(tanggal_pesanan)=? AND YEAR(tanggal_pesanan)=?");
        $stmt->bind_param('ii', $bulan, $tahun);
        $stmt->execute();
        $ringkasan = $stmt->get_result()->fetch_assoc();
        $stmt->close();

        $stmt = $conn->prepare("SELECT status_pesanan, COUNT(*) AS jumlah FROM pesanan
                                WHERE MONTH(tanggal_pesanan)=? AND YEAR(tanggal_pesanan)=?
                                GROUP BY status_pesanan");
        $stmt->bind_param('ii', $bulan, $tahun);
        $stmt->execute();
        $per_status = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);
        $stmt->close();

        $stmt = $conn->prepare("SELECT pr.nama_produk, SUM(d.jumlah) AS total_jumlah, SUM(d.harga_saat_pesan * d.jumlah) AS total_nilai
                                FROM detail_pesanan d
                                JOIN pesanan p ON p.no_pesanan = d.no_pesanan
                                JOIN produk pr ON pr.id_produk = d.id_produk
                                WHERE MONTH(p.tanggal_pesanan)=? AND YEAR(p.tanggal_pesanan)=?
                                GROUP BY pr.id_produk ORDER BY total_nilai DESC");
        $stmt->bind_param('ii', $bulan, $tahun);
        $stmt->execute();
        $per_produk = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);
        $stmt->close();

        json_response([
            'sukses' => true,
            'periode' => ['bulan' => $bulan, 'tahun' => $tahun],
            'ringkasan' => [
                'jumlah_pesanan' => (int)$ringkasan['jumlah_pesanan'],
                'total_transaksi' => (float)$ringkasan['total_transaksi'],
            ],
            'per_status' => $per_status,
            'per_produk' => $per_produk,
        ]);

    default:
        json_response(['sukses' => false, 'pesan' => 'Aksi tidak dikenal'], 404);
}
