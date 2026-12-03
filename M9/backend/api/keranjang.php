<?php
// Keranjang belanja pelanggan
// SDD 7.1 Modul Pelanggan: Keranjang (tambah, ubah, hapus, daftar)
require_once __DIR__ . '/../config/database.php';

$action = $_GET['action'] ?? '';
$data = body_json();

switch ($action) {
    case 'daftar':
        // GET /api/keranjang.php?action=daftar&id_pelanggan=N
        $id = (int)($_GET['id_pelanggan'] ?? 0);
        $stmt = $conn->prepare("SELECT k.id_keranjang, k.id_produk, k.id_varian, k.jumlah,
                                       p.nama_produk, p.harga, p.gambar, p.status_tersedia,
                                       v.ukuran, v.warna_finishing
                                FROM keranjang k
                                JOIN produk p ON p.id_produk = k.id_produk
                                LEFT JOIN varian_produk v ON v.id_varian = k.id_varian
                                WHERE k.id_pelanggan = ? ORDER BY k.id_keranjang DESC");
        $stmt->bind_param('i', $id);
        $stmt->execute();
        $rows = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);
        $stmt->close();
        foreach ($rows as &$r) {
            // mysqli mengembalikan semua kolom sebagai string; konversi ke angka
            $r['id_keranjang'] = (int)$r['id_keranjang'];
            $r['id_produk'] = (int)$r['id_produk'];
            $r['jumlah'] = (int)$r['jumlah'];
            $r['harga'] = (float)$r['harga'];
            $r['subtotal'] = $r['harga'] * $r['jumlah'];
        }
        $total = array_sum(array_column($rows, 'subtotal'));
        json_response(['sukses' => true, 'keranjang' => $rows, 'total' => (float)$total]);

    case 'tambah':
        // POST /api/keranjang.php?action=tambah  body: {id_pelanggan, id_produk, id_varian?, jumlah}
        require_fields($data, ['id_pelanggan', 'id_produk', 'jumlah']);
        $id_pelanggan = (int)$data['id_pelanggan'];
        $id_produk = (int)$data['id_produk'];
        $id_varian = isset($data['id_varian']) && $data['id_varian'] !== null && $data['id_varian'] !== '' ? (int)$data['id_varian'] : null;
        $jumlah = (int)$data['jumlah'];

        if ($jumlah <= 0) json_response(['sukses' => false, 'pesan' => 'Jumlah harus lebih dari 0'], 400);

        // Cek produk ada dan tersedia
        $stmt = $conn->prepare("SELECT status_tersedia FROM produk WHERE id_produk = ?");
        $stmt->bind_param('i', $id_produk);
        $stmt->execute();
        $row = $stmt->get_result()->fetch_assoc();
        $stmt->close();
        if (!$row) json_response(['sukses' => false, 'pesan' => 'Produk tidak ditemukan'], 404);
        if (!$row['status_tersedia']) json_response(['sukses' => false, 'pesan' => 'Produk sedang tidak tersedia'], 400);

        // Jika sudah ada di keranjang, tambah jumlahnya
        if ($id_varian === null) {
            $stmt = $conn->prepare("SELECT id_keranjang, jumlah FROM keranjang WHERE id_pelanggan=? AND id_produk=? AND id_varian IS NULL");
            $stmt->bind_param('ii', $id_pelanggan, $id_produk);
        } else {
            $stmt = $conn->prepare("SELECT id_keranjang, jumlah FROM keranjang WHERE id_pelanggan=? AND id_produk=? AND id_varian=?");
            $stmt->bind_param('iii', $id_pelanggan, $id_produk, $id_varian);
        }
        $stmt->execute();
        $existing = $stmt->get_result()->fetch_assoc();
        $stmt->close();

        if ($existing) {
            $newJumlah = $existing['jumlah'] + $jumlah;
            $stmt = $conn->prepare("UPDATE keranjang SET jumlah=? WHERE id_keranjang=?");
            $stmt->bind_param('ii', $newJumlah, $existing['id_keranjang']);
            $stmt->execute();
            $stmt->close();
        } else {
            $stmt = $conn->prepare("INSERT INTO keranjang (id_pelanggan, id_produk, id_varian, jumlah) VALUES (?, ?, ?, ?)");
            $stmt->bind_param('iiii', $id_pelanggan, $id_produk, $id_varian, $jumlah);
            $stmt->execute();
            $stmt->close();
        }
        json_response(['sukses' => true, 'pesan' => 'Produk berhasil ditambahkan ke keranjang'], 201);

    case 'ubah':
        // PUT /api/keranjang.php?action=ubah&id_keranjang=N  body: {jumlah}
        $id = (int)($_GET['id_keranjang'] ?? 0);
        require_fields($data, ['jumlah']);
        $jumlah = (int)$data['jumlah'];
        if ($jumlah <= 0) json_response(['sukses' => false, 'pesan' => 'Jumlah harus lebih dari 0'], 400);
        $stmt = $conn->prepare("UPDATE keranjang SET jumlah=? WHERE id_keranjang=?");
        $stmt->bind_param('ii', $jumlah, $id);
        $stmt->execute();
        $stmt->close();
        json_response(['sukses' => true, 'pesan' => 'Keranjang diperbarui']);

    case 'hapus':
        // DELETE /api/keranjang.php?action=hapus&id_keranjang=N
        $id = (int)($_GET['id_keranjang'] ?? 0);
        $stmt = $conn->prepare("DELETE FROM keranjang WHERE id_keranjang=?");
        $stmt->bind_param('i', $id);
        $stmt->execute();
        $stmt->close();
        json_response(['sukses' => true, 'pesan' => 'Produk berhasil dihapus dari keranjang']);

    case 'hapus_terpilih':
        // POST /api/keranjang.php?action=hapus_terpilih  body: {id_pelanggan, id_keranjang: [..]}
        require_fields($data, ['id_pelanggan']);
        $id_pelanggan = (int)$data['id_pelanggan'];
        $ids = $data['id_keranjang'] ?? [];
        if (!is_array($ids) || empty($ids)) json_response(['sukses' => false, 'pesan' => 'Tidak ada item dipilih'], 400);
        $placeholders = implode(',', array_fill(0, count($ids), '?'));
        $types = str_repeat('i', count($ids) + 1);
        $params = [$id_pelanggan, ...array_map('intval', $ids)];
        $stmt = $conn->prepare("DELETE FROM keranjang WHERE id_pelanggan=? AND id_keranjang IN ($placeholders)");
        $stmt->bind_param($types, ...$params);
        $stmt->execute();
        $stmt->close();
        json_response(['sukses' => true, 'pesan' => 'Item terpilih berhasil dihapus']);

    default:
        json_response(['sukses' => false, 'pesan' => 'Aksi tidak dikenal'], 404);
}
