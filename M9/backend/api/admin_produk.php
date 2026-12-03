<?php
// Admin: kelola produk (tambah, ubah, hapus, daftar)
// SDD 7.1 Modul Admin: Kelola Produk (UC-15)
require_once __DIR__ . '/../config/database.php';

$action = $_GET['action'] ?? '';

switch ($action) {
    case 'daftar':
        // GET /api/admin_produk.php?action=daftar[&q=]
        $q = trim($_GET['q'] ?? '');
        $sql = "SELECT p.*, s.nama_subkategori, k.nama_kategori
                FROM produk p
                JOIN subkategori s ON s.id_subkategori = p.id_subkategori
                JOIN kategori k ON k.id_kategori = s.id_kategori";
        $params = []; $types = '';
        if ($q !== '') {
            $sql .= " WHERE p.nama_produk LIKE ? OR p.deskripsi LIKE ?";
            $like = "%$q%";
            $params = [$like, $like]; $types = 'ss';
        }
        $sql .= " ORDER BY p.id_produk DESC";
        $stmt = $conn->prepare($sql);
        if ($params) $stmt->bind_param($types, ...$params);
        $stmt->execute();
        $rows = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);
        $stmt->close();
        foreach ($rows as &$r) {
            $r['harga'] = (float)$r['harga'];
            $r['status_tersedia'] = (bool)$r['status_tersedia'];
        }
        json_response(['sukses' => true, 'produk' => $rows]);

    case 'tambah':
        // POST /api/admin_produk.php?action=tambah  (multipart form atau JSON)
        $ct = $_SERVER['CONTENT_TYPE'] ?? '';
        if (str_contains($ct, 'multipart/form-data')) {
            $data = $_POST;
            $file = $_FILES['gambar'] ?? null;
        } else {
            $data = body_json();
            $file = null;
        }
        require_fields($data, ['id_subkategori', 'nama_produk', 'deskripsi', 'harga']);

        $harga = (float)$data['harga'];
        if ($harga <= 0) json_response(['sukses' => false, 'pesan' => 'Harga harus lebih dari 0'], 400);

        $filename = null;
        if ($file && $file['error'] === UPLOAD_ERR_OK) {
            $ext = strtolower(pathinfo($file['name'], PATHINFO_EXTENSION));
            if (!in_array($ext, ['jpg', 'jpeg', 'png', 'webp'])) {
                json_response(['sukses' => false, 'pesan' => 'Format gambar tidak valid'], 400);
            }
            $dir = __DIR__ . '/../uploads/produk';
            if (!is_dir($dir)) mkdir($dir, 0777, true);
            $filename = 'produk_' . time() . '_' . mt_rand(1000, 9999) . '.' . $ext;
            move_uploaded_file($file['tmp_name'], "$dir/$filename");
        }

        $spesifikasi = $data['spesifikasi'] ?? '';
        $tersedia = isset($data['status_tersedia']) ? (int)(bool)$data['status_tersedia'] : 1;
        $id_admin = (int)($data['id_admin'] ?? 1);

        $stmt = $conn->prepare("INSERT INTO produk (id_subkategori, id_admin, nama_produk, deskripsi, spesifikasi, harga, gambar, status_tersedia) VALUES (?, ?, ?, ?, ?, ?, ?, ?)");
        $stmt->bind_param('iisssdsi', $data['id_subkategori'], $id_admin, $data['nama_produk'], $data['deskripsi'], $spesifikasi, $harga, $filename, $tersedia);
        $stmt->execute();
        $id = $conn->insert_id;
        $stmt->close();

        json_response(['sukses' => true, 'pesan' => 'Produk berhasil ditambahkan', 'id_produk' => $id], 201);

    case 'ubah':
        // PUT atau POST — JSON atau multipart (dengan gambar)
        $ct = $_SERVER['CONTENT_TYPE'] ?? '';
        if (str_contains($ct, 'multipart/form-data')) {
            $data = $_POST;
            $file = $_FILES['gambar'] ?? null;
        } else {
            $data = body_json();
            $file = null;
        }
        require_fields($data, ['id_subkategori', 'nama_produk', 'deskripsi', 'harga']);

        $id = (int)($_GET['id_produk'] ?? 0);
        if ($id <= 0) json_response(['sukses' => false, 'pesan' => 'ID produk tidak valid'], 400);

        $harga = (float)$data['harga'];
        if ($harga <= 0) json_response(['sukses' => false, 'pesan' => 'Harga harus lebih dari 0'], 400);

        $spesifikasi = $data['spesifikasi'] ?? '';
        $tersedia = isset($data['status_tersedia']) ? (int)(bool)$data['status_tersedia'] : 1;

        // Upload gambar jika ada file baru
        $gambarBaru = null;
        if ($file && $file['error'] === UPLOAD_ERR_OK) {
            $ext = strtolower(pathinfo($file['name'], PATHINFO_EXTENSION));
            if (!in_array($ext, ['jpg', 'jpeg', 'png', 'webp'])) {
                json_response(['sukses' => false, 'pesan' => 'Format gambar tidak valid'], 400);
            }
            $dir = __DIR__ . '/../uploads/produk';
            if (!is_dir($dir)) mkdir($dir, 0777, true);
            $gambarBaru = 'produk_' . time() . '_' . mt_rand(1000, 9999) . '.' . $ext;
            move_uploaded_file($file['tmp_name'], "$dir/$gambarBaru");
        }

        if ($gambarBaru) {
            $stmt = $conn->prepare("UPDATE produk SET id_subkategori=?, nama_produk=?, deskripsi=?, spesifikasi=?, harga=?, status_tersedia=?, gambar=? WHERE id_produk=?");
            $stmt->bind_param('issssdsi', $data['id_subkategori'], $data['nama_produk'], $data['deskripsi'], $spesifikasi, $harga, $tersedia, $gambarBaru, $id);
        } else {
            $stmt = $conn->prepare("UPDATE produk SET id_subkategori=?, nama_produk=?, deskripsi=?, spesifikasi=?, harga=?, status_tersedia=? WHERE id_produk=?");
            $stmt->bind_param('isssdsi', $data['id_subkategori'], $data['nama_produk'], $data['deskripsi'], $spesifikasi, $harga, $tersedia, $id);
        }
        $stmt->execute();
        $stmt->close();

        json_response(['sukses' => true, 'pesan' => 'Produk berhasil diperbarui']);

    case 'hapus':
        // DELETE /api/admin_produk.php?action=hapus&id_produk=N
        $id = (int)($_GET['id_produk'] ?? 0);
        $stmt = $conn->prepare("DELETE FROM produk WHERE id_produk=?");
        $stmt->bind_param('i', $id);
        $stmt->execute();
        $stmt->close();
        json_response(['sukses' => true, 'pesan' => 'Produk berhasil dihapus']);

    default:
        json_response(['sukses' => false, 'pesan' => 'Aksi tidak dikenal'], 404);
}
