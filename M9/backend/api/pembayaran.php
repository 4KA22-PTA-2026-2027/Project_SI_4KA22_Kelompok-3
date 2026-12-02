<?php
// Pembayaran: pelanggan unggah bukti, admin verifikasi
// SDD 7.1 Modul Pelanggan: Pembayaran; Modul Admin: Verifikasi Pembayaran
require_once __DIR__ . '/../config/database.php';

$action = $_GET['action'] ?? '';

switch ($action) {
    case 'unggah':
        // POST multipart/form-data
        // Fields: no_pesanan, id_pelangan, file: bukti (jpg/png/webp, max 5MB)
        $no = $_POST['no_pesanan'] ?? '';
        $id_pelanggan = (int)($_POST['id_pelanggan'] ?? 0);
        if ($no === '' || $id_pelanggan <= 0) {
            json_response(['sukses' => false, 'pesan' => 'Data belum lengkap'], 400);
        }
        if (!isset($_FILES['bukti']) || $_FILES['bukti']['error'] !== UPLOAD_ERR_OK) {
            json_response(['sukses' => false, 'pesan' => 'Bukti pembayaran tidak valid'], 400);
        }

        $file = $_FILES['bukti'];
        $ext = strtolower(pathinfo($file['name'], PATHINFO_EXTENSION));
        if (!in_array($ext, ['jpg', 'jpeg', 'png', 'webp'])) {
            json_response(['sukses' => false, 'pesan' => 'Format gambar tidak valid (jpg/png/webp)'], 400);
        }
        if ($file['size'] > 5 * 1024 * 1024) {
            json_response(['sukses' => false, 'pesan' => 'Ukuran file maksimal 5 MB'], 400);
        }

        // Cek pesanan milik pelanggan ini dan statusnya
        $stmt = $conn->prepare("SELECT id_pelanggan, status_pesanan FROM pesanan WHERE no_pesanan = ?");
        $stmt->bind_param('s', $no);
        $stmt->execute();
        $p = $stmt->get_result()->fetch_assoc();
        $stmt->close();
        if (!$p || (int)$p['id_pelanggan'] !== $id_pelanggan) {
            json_response(['sukses' => false, 'pesan' => 'Pesanan tidak ditemukan'], 404);
        }
        if ($p['status_pesanan'] !== 'Menunggu Pembayaran') {
            json_response(['sukses' => false, 'pesan' => 'Pesanan tidak dalam status menunggu pembayaran'], 400);
        }

        $dir = __DIR__ . '/../uploads/bukti';
        if (!is_dir($dir)) mkdir($dir, 0777, true);
        $filename = 'bukti_' . $no . '_' . time() . '.' . $ext;
        if (!move_uploaded_file($file['tmp_name'], "$dir/$filename")) {
            json_response(['sukses' => false, 'pesan' => 'Gagal menyimpan berkas'], 500);
        }

        $status = 'Menunggu Verifikasi';
        $stmt = $conn->prepare("INSERT INTO pembayaran (no_pesanan, bukti_pembayaran, status_pembayaran) VALUES (?, ?, ?)");
        $stmt->bind_param('sss', $no, $filename, $status);
        $stmt->execute();
        $stmt->close();

        tambah_notifikasi($conn, $id_pelanggan, $no, "Bukti pembayaran untuk pesanan $no sudah dikirim, menunggu verifikasi admin.");
        json_response(['sukses' => true, 'pesan' => 'Bukti pembayaran berhasil dikirim, menunggu verifikasi'], 201);

    case 'riwayat':
        // GET /api/pembayaran.php?action=riwayat&no_pesanan=...&id_pelanggan=N
        $no = $_GET['no_pesanan'] ?? '';
        $id = (int)($_GET['id_pelanggan'] ?? 0);
        $stmt = $conn->prepare("SELECT pay.* FROM pembayaran pay JOIN pesanan p ON p.no_pesanan = pay.no_pesanan
                                WHERE pay.no_pesanan = ? AND p.id_pelanggan = ? ORDER BY pay.id_pembayaran DESC");
        $stmt->bind_param('si', $no, $id);
        $stmt->execute();
        $rows = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);
        $stmt->close();
        json_response(['sukses' => true, 'pembayaran' => $rows]);

    default:
        json_response(['sukses' => false, 'pesan' => 'Aksi tidak dikenal'], 404);
}
