<?php
// Kategori dan subkategori produk
// SDD 7.1 Modul Pelanggan: Kategori
require_once __DIR__ . '/../config/database.php';

$action = $_GET['action'] ?? 'daftar';

switch ($action) {
    case 'daftar':
        // GET /api/kategori.php?action=daftar
        // Kembalikan semua kategori + subkategori masing-masing
        $kategori = $conn->query("SELECT id_kategori, nama_kategori, deskripsi FROM kategori ORDER BY id_kategori ASC")->fetch_all(MYSQLI_ASSOC);

        $sub = $conn->query("SELECT id_subkategori, id_kategori, nama_subkategori FROM subkategori ORDER BY id_subkategori ASC")->fetch_all(MYSQLI_ASSOC);

        // mysqli mengembalikan semua kolom sebagai string; cast dulu supaya
        // aplikasi Flutter tidak error "type 'String' is not a subtype of type 'int'".
        foreach ($kategori as &$k) {
            $k['id_kategori'] = (int)$k['id_kategori'];
            $k['subkategori'] = array_values(array_filter($sub, fn($s) => (int)$s['id_kategori'] === $k['id_kategori']));
            foreach ($k['subkategori'] as &$s) {
                $s['id_subkategori'] = (int)$s['id_subkategori'];
                $s['id_kategori'] = (int)$s['id_kategori'];
            }
            unset($s);
        }
        unset($k);
        json_response(['sukses' => true, 'kategori' => $kategori]);

    case 'subkategori':
        // GET /api/kategori.php?action=subkategori&id_kategori=N
        $id = (int)($_GET['id_kategori'] ?? 0);
        $stmt = $conn->prepare("SELECT id_subkategori, id_kategori, nama_subkategori FROM subkategori WHERE id_kategori = ? ORDER BY id_subkategori ASC");
        $stmt->bind_param('i', $id);
        $stmt->execute();
        $rows = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);
        $stmt->close();
        foreach ($rows as &$r) {
            $r['id_subkategori'] = (int)$r['id_subkategori'];
            $r['id_kategori'] = (int)$r['id_kategori'];
        }
        unset($r);
        json_response(['sukses' => true, 'subkategori' => $rows]);

    default:
        json_response(['sukses' => false, 'pesan' => 'Aksi tidak dikenal'], 404);
}
