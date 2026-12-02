<?php
// Notifikasi dalam aplikasi pelanggan (KF-11)
require_once __DIR__ . '/../config/database.php';

$action = $_GET['action'] ?? 'daftar';

switch ($action) {
    case 'daftar':
        // GET /api/notifikasi.php?action=daftar&id_pelanggan=N
        $id = (int)($_GET['id_pelanggan'] ?? 0);
        $stmt = $conn->prepare("SELECT id_notifikasi, no_pesanan, pesan, sudah_dibaca, waktu
                                FROM notifikasi WHERE id_pelanggan = ? ORDER BY waktu DESC LIMIT 50");
        $stmt->bind_param('i', $id);
        $stmt->execute();
        $rows = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);
        $stmt->close();
        json_response(['sukses' => true, 'notifikasi' => $rows]);

    case 'baca':
        // PUT /api/notifikasi.php?action=baca&id_pelanggan=N
        $id = (int)($_GET['id_pelanggan'] ?? 0);
        $stmt = $conn->prepare("UPDATE notifikasi SET sudah_dibaca = 1 WHERE id_pelanggan = ?");
        $stmt->bind_param('i', $id);
        $stmt->execute();
        $stmt->close();
        json_response(['sukses' => true, 'pesan' => 'Notifikasi ditandai sudah dibaca']);

    default:
        json_response(['sukses' => false, 'pesan' => 'Aksi tidak dikenal'], 404);
}
