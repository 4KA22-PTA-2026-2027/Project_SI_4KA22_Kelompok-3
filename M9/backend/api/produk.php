<?php
// Katalog produk: daftar, detail, cari, filter, urutkan
// SDD 7.1 Modul Pelanggan: Katalog Produk, Detail Produk
require_once __DIR__ . '/../config/database.php';

$action = $_GET['action'] ?? 'daftar';

switch ($action) {
    case 'daftar':
        // GET /api/produk.php?action=daftar
        // Parameter opsional: q (kata kunci), id_subkategori, id_kategori, min_harga, max_harga, urut (harga_asc|harga_desc|nama), tersedia
        $q = trim($_GET['q'] ?? '');
        $id_sub = (int)($_GET['id_subkategori'] ?? 0);
        $id_kat = (int)($_GET['id_kategori'] ?? 0);
        $min = $_GET['min_harga'] ?? null;
        $max = $_GET['max_harga'] ?? null;
        $urut = $_GET['urut'] ?? '';
        $tersedia = $_GET['tersedia'] ?? '';

        $sql = "SELECT p.id_produk, p.nama_produk, p.deskripsi, p.spesifikasi, p.harga, p.gambar, p.status_tersedia,
                       s.nama_subkategori, k.id_kategori, k.nama_kategori
                FROM produk p
                JOIN subkategori s ON s.id_subkategori = p.id_subkategori
                JOIN kategori k ON k.id_kategori = s.id_kategori
                WHERE 1=1";
        $params = [];
        $types = '';

        if ($q !== '') {
            $sql .= " AND (p.nama_produk LIKE ? OR p.deskripsi LIKE ? OR p.spesifikasi LIKE ?)";
            $like = "%$q%";
            $params = [...$params, $like, $like, $like];
            $types .= 'sss';
        }
        if ($id_sub > 0) {
            $sql .= " AND p.id_subkategori = ?";
            $params[] = $id_sub; $types .= 'i';
        }
        if ($id_kat > 0) {
            $sql .= " AND k.id_kategori = ?";
            $params[] = $id_kat; $types .= 'i';
        }
        if ($min !== null && $min !== '') {
            $sql .= " AND p.harga >= ?";
            $params[] = (float)$min; $types .= 'd';
        }
        if ($max !== null && $max !== '') {
            $sql .= " AND p.harga <= ?";
            $params[] = (float)$max; $types .= 'd';
        }
        if ($tersedia === '1') {
            $sql .= " AND p.status_tersedia = 1";
        }
        switch ($urut) {
            case 'harga_asc': $sql .= " ORDER BY p.harga ASC"; break;
            case 'harga_desc': $sql .= " ORDER BY p.harga DESC"; break;
            case 'nama': $sql .= " ORDER BY p.nama_produk ASC"; break;
            default: $sql .= " ORDER BY p.id_produk DESC";
        }

        $stmt = $conn->prepare($sql);
        if ($params) $stmt->bind_param($types, ...$params);
        $stmt->execute();
        $rows = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);
        $stmt->close();

        foreach ($rows as &$r) {
            $r['id_produk'] = (int)$r['id_produk'];
            $r['harga'] = (float)$r['harga'];
            $r['status_tersedia'] = (bool)$r['status_tersedia'];
        }
        json_response(['sukses' => true, 'jumlah' => count($rows), 'produk' => $rows]);

    case 'detail':
        // GET /api/produk.php?action=detail&id_produk=N
        $id = (int)($_GET['id_produk'] ?? 0);
        if ($id <= 0) json_response(['sukses' => false, 'pesan' => 'ID produk tidak valid'], 400);

        $stmt = $conn->prepare("SELECT p.*, s.nama_subkategori, k.id_kategori, k.nama_kategori
                                FROM produk p
                                JOIN subkategori s ON s.id_subkategori = p.id_subkategori
                                JOIN kategori k ON k.id_kategori = s.id_kategori
                                WHERE p.id_produk = ?");
        $stmt->bind_param('i', $id);
        $stmt->execute();
        $row = $stmt->get_result()->fetch_assoc();
        $stmt->close();

        if (!$row) json_response(['sukses' => false, 'pesan' => 'Produk tidak ditemukan'], 404);

        $row['harga'] = (float)$row['harga'];
        $row['status_tersedia'] = (bool)$row['status_tersedia'];

        // Ambil varian produk
        $stmt = $conn->prepare("SELECT id_varian, ukuran, panjang, warna_finishing FROM varian_produk WHERE id_produk = ?");
        $stmt->bind_param('i', $id);
        $stmt->execute();
        $row['varian'] = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);
        $stmt->close();
        foreach ($row['varian'] as &$v) {
            $v['id_varian'] = (int)$v['id_varian'];
        }
        unset($v);
        $row['id_produk'] = (int)$row['id_produk'];
        $row['id_subkategori'] = (int)($row['id_subkategori'] ?? 0);
        $row['id_kategori'] = (int)$row['id_kategori'];

        json_response(['sukses' => true, 'produk' => $row]);

    case 'populer':
        // GET /api/produk.php?action=populer&limit=6
        $limit = (int)($_GET['limit'] ?? 6);
        $stmt = $conn->prepare("SELECT p.id_produk, p.nama_produk, p.harga, p.gambar, p.status_tersedia, s.nama_subkategori, k.nama_kategori
                                FROM produk p
                                JOIN subkategori s ON s.id_subkategori = p.id_subkategori
                                JOIN kategori k ON k.id_kategori = s.id_kategori
                                WHERE p.status_tersedia = 1
                                ORDER BY p.id_produk ASC
                                LIMIT ?");
        $stmt->bind_param('i', $limit);
        $stmt->execute();
        $rows = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);
        $stmt->close();
        foreach ($rows as &$r) {
            $r['id_produk'] = (int)$r['id_produk'];
            $r['harga'] = (float)$r['harga'];
            $r['status_tersedia'] = (bool)$r['status_tersedia'];
        }
        json_response(['sukses' => true, 'produk' => $rows]);

    default:
        json_response(['sukses' => false, 'pesan' => 'Aksi tidak dikenal'], 404);
}
