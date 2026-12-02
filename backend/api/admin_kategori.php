<?php
// Admin: kelola kategori dan subkategori (UC-16, UC-17)
require_once __DIR__ . '/../config/database.php';

$action = $_GET['action'] ?? '';
$data = body_json();

switch ($action) {
    // ===== KATEGORI =====
    case 'kategori_daftar':
        $rows = $conn->query("SELECT k.*, (SELECT COUNT(*) FROM subkategori s WHERE s.id_kategori = k.id_kategori) AS jumlah_subkategori
                              FROM kategori k ORDER BY k.id_kategori ASC")->fetch_all(MYSQLI_ASSOC);
        json_response(['sukses' => true, 'kategori' => $rows]);

    case 'kategori_tambah':
        require_fields($data, ['nama_kategori']);
        $deskripsi = $data['deskripsi'] ?? '';
        $id_admin = (int)($data['id_admin'] ?? 1);
        $stmt = $conn->prepare("INSERT INTO kategori (id_admin, nama_kategori, deskripsi) VALUES (?, ?, ?)");
        $stmt->bind_param('iss', $id_admin, $data['nama_kategori'], $deskripsi);
        $stmt->execute();
        $id = $conn->insert_id;
        $stmt->close();
        json_response(['sukses' => true, 'pesan' => 'Kategori berhasil disimpan', 'id_kategori' => $id], 201);

    case 'kategori_ubah':
        $id = (int)($_GET['id_kategori'] ?? 0);
        require_fields($data, ['nama_kategori']);
        $deskripsi = $data['deskripsi'] ?? '';
        $stmt = $conn->prepare("UPDATE kategori SET nama_kategori=?, deskripsi=? WHERE id_kategori=?");
        $stmt->bind_param('ssi', $data['nama_kategori'], $deskripsi, $id);
        $stmt->execute();
        $stmt->close();
        json_response(['sukses' => true, 'pesan' => 'Kategori berhasil diperbarui']);

    case 'kategori_hapus':
        $id = (int)($_GET['id_kategori'] ?? 0);
        $stmt = $conn->prepare("DELETE FROM kategori WHERE id_kategori=?");
        $stmt->bind_param('i', $id);
        $stmt->execute();
        $stmt->close();
        json_response(['sukses' => true, 'pesan' => 'Kategori berhasil dihapus']);

    // ===== SUBKATEGORI =====
    case 'subkategori_daftar':
        $rows = $conn->query("SELECT s.*, k.nama_kategori FROM subkategori s JOIN kategori k ON k.id_kategori = s.id_kategori ORDER BY s.id_kategori, s.id_subkategori")->fetch_all(MYSQLI_ASSOC);
        json_response(['sukses' => true, 'subkategori' => $rows]);

    case 'subkategori_tambah':
        require_fields($data, ['id_kategori', 'nama_subkategori']);
        $stmt = $conn->prepare("INSERT INTO subkategori (id_kategori, nama_subkategori) VALUES (?, ?)");
        $stmt->bind_param('is', $data['id_kategori'], $data['nama_subkategori']);
        $stmt->execute();
        $id = $conn->insert_id;
        $stmt->close();
        json_response(['sukses' => true, 'pesan' => 'Subkategori berhasil disimpan', 'id_subkategori' => $id], 201);

    case 'subkategori_ubah':
        $id = (int)($_GET['id_subkategori'] ?? 0);
        require_fields($data, ['id_kategori', 'nama_subkategori']);
        $stmt = $conn->prepare("UPDATE subkategori SET id_kategori=?, nama_subkategori=? WHERE id_subkategori=?");
        $stmt->bind_param('isi', $data['id_kategori'], $data['nama_subkategori'], $id);
        $stmt->execute();
        $stmt->close();
        json_response(['sukses' => true, 'pesan' => 'Subkategori berhasil diperbarui']);

    case 'subkategori_hapus':
        $id = (int)($_GET['id_subkategori'] ?? 0);
        $stmt = $conn->prepare("DELETE FROM subkategori WHERE id_subkategori=?");
        $stmt->bind_param('i', $id);
        $stmt->execute();
        $stmt->close();
        json_response(['sukses' => true, 'pesan' => 'Subkategori berhasil dihapus']);

    default:
        json_response(['sukses' => false, 'pesan' => 'Aksi tidak dikenal'], 404);
}
