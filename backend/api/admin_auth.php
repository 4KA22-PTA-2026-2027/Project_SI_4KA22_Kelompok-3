<?php
// Autentikasi admin: login, ubah password
// SDD 7.1 Modul Admin: Autentikasi Admin
require_once __DIR__ . '/../config/database.php';

$action = $_GET['action'] ?? '';
$data = body_json();

switch ($action) {
    case 'login':
        require_fields($data, ['nama_pengguna', 'kata_sandi']);

        $stmt = $conn->prepare("SELECT id_admin, nama_admin, nama_pengguna, kata_sandi, peran FROM admin WHERE nama_pengguna = ?");
        $stmt->bind_param('s', $data['nama_pengguna']);
        $stmt->execute();
        $row = $stmt->get_result()->fetch_assoc();
        $stmt->close();

        if (!$row || !password_verify($data['kata_sandi'], $row['kata_sandi'])) {
            json_response(['sukses' => false, 'pesan' => 'Username atau password salah'], 401);
        }
        unset($row['kata_sandi']);
        json_response(['sukses' => true, 'pesan' => 'Login admin berhasil', 'admin' => $row]);

    case 'password':
        // PUT /api/admin_auth.php?action=password&id_admin=N
        $id = (int)($_GET['id_admin'] ?? 0);
        require_fields($data, ['kata_sandi_lama', 'kata_sandi_baru']);
        if ($id <= 0) {
            json_response(['sukses' => false, 'pesan' => 'Admin tidak valid'], 400);
        }
        if (strlen($data['kata_sandi_baru']) < 6) {
            json_response(['sukses' => false, 'pesan' => 'Password baru minimal 6 karakter'], 422);
        }
        $stmt = $conn->prepare("SELECT kata_sandi FROM admin WHERE id_admin = ?");
        $stmt->bind_param('i', $id);
        $stmt->execute();
        $row = $stmt->get_result()->fetch_assoc();
        $stmt->close();
        if (!$row || !password_verify($data['kata_sandi_lama'], $row['kata_sandi'])) {
            json_response(['sukses' => false, 'pesan' => 'Password lama salah'], 401);
        }
        if ($data['kata_sandi_baru'] === $data['kata_sandi_lama']) {
            json_response(['sukses' => false, 'pesan' => 'Password baru harus berbeda dari password lama'], 422);
        }
        $hash = password_hash($data['kata_sandi_baru'], PASSWORD_DEFAULT);
        $stmt = $conn->prepare("UPDATE admin SET kata_sandi=? WHERE id_admin=?");
        $stmt->bind_param('si', $hash, $id);
        $stmt->execute();
        $stmt->close();
        json_response(['sukses' => true, 'pesan' => 'Password berhasil diubah']);

    default:
        json_response(['sukses' => false, 'pesan' => 'Aksi tidak dikenal'], 404);
}
