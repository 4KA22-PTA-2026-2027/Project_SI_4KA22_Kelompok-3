<?php
// Autentikasi pelanggan: register, login, profil, ubah password
// SDD 7.1 Modul Pelanggan: Autentikasi, Registrasi, Profil
require_once __DIR__ . '/../config/database.php';

$action = $_GET['action'] ?? '';
$data = body_json();

// Kolom profil yang boleh dibaca aplikasi (password tidak pernah dikirim balik).
const KOLOM_PROFIL = 'id_pelanggan, nama, email, no_telepon, alamat';

switch ($action) {
    case 'register':
        require_fields($data, ['nama', 'email', 'no_telepon', 'password']);

        if (!filter_var($data['email'], FILTER_VALIDATE_EMAIL)) {
            json_response(['sukses' => false, 'pesan' => 'Email tidak valid'], 400);
        }
        if (strlen($data['password']) < 8) {
            json_response(['sukses' => false, 'pesan' => 'Password minimal 8 karakter'], 400);
        }

        $stmt = $conn->prepare("SELECT id_pelanggan FROM pelanggan WHERE email = ?");
        $stmt->bind_param('s', $data['email']);
        $stmt->execute();
        if ($stmt->get_result()->num_rows > 0) {
            json_response(['sukses' => false, 'pesan' => 'Email sudah terdaftar'], 409);
        }
        $stmt->close();

        $hash = password_hash($data['password'], PASSWORD_DEFAULT);
        $stmt = $conn->prepare("INSERT INTO pelanggan (nama, email, no_telepon, password) VALUES (?, ?, ?, ?)");
        $stmt->bind_param('ssss', $data['nama'], $data['email'], $data['no_telepon'], $hash);
        $stmt->execute();
        $id = $conn->insert_id;
        $stmt->close();

        json_response(['sukses' => true, 'pesan' => 'Registrasi berhasil', 'id_pelanggan' => $id], 201);

    case 'login':
        require_fields($data, ['email', 'password']);

        $stmt = $conn->prepare("SELECT id_pelanggan, nama, email, no_telepon, alamat, password FROM pelanggan WHERE email = ?");
        $stmt->bind_param('s', $data['email']);
        $stmt->execute();
        $row = $stmt->get_result()->fetch_assoc();
        $stmt->close();

        if (!$row || !password_verify($data['password'], $row['password'])) {
            json_response(['sukses' => false, 'pesan' => 'Email atau password salah'], 401);
        }
        unset($row['password']);
        // mysqli mengembalikan id sebagai string; cast agar konsisten dengan
        // parameter int di aplikasi Flutter.
        $row['id_pelanggan'] = (int)$row['id_pelanggan'];
        json_response(['sukses' => true, 'pesan' => 'Login berhasil', 'pelanggan' => $row]);

    case 'detail':
        // GET /api/auth.php?action=detail&id_pelanggan=N
        // Dipakai layar Profil dan Edit Profil untuk mengambil data terbaru dari
        // server, bukan dari cache shared_preferences yang bisa sudah usang.
        $id = (int)($_GET['id_pelanggan'] ?? 0);
        if ($id <= 0) json_response(['sukses' => false, 'pesan' => 'ID pelanggan tidak valid'], 400);

        $stmt = $conn->prepare("SELECT " . KOLOM_PROFIL . " FROM pelanggan WHERE id_pelanggan = ?");
        $stmt->bind_param('i', $id);
        $stmt->execute();
        $row = $stmt->get_result()->fetch_assoc();
        $stmt->close();

        if (!$row) json_response(['sukses' => false, 'pesan' => 'Pelanggan tidak ditemukan'], 404);
        $row['id_pelanggan'] = (int)$row['id_pelanggan'];
        json_response(['sukses' => true, 'pelanggan' => $row]);

    case 'profil':
        // PUT /api/auth.php?action=profil&id_pelanggan=N
        // body: {nama, email, no_telepon, alamat}
        $id = (int)($_GET['id_pelanggan'] ?? 0);
        if ($id <= 0) json_response(['sukses' => false, 'pesan' => 'ID pelanggan tidak valid'], 400);
        require_fields($data, ['nama', 'email', 'no_telepon']);

        $nama = trim($data['nama']);
        $email = trim($data['email']);
        $telepon = trim($data['no_telepon']);
        $alamat = trim($data['alamat'] ?? '');

        // Validasi sama ketatnya dengan saat registrasi, supaya data yang masuk
        // lewat edit profil tidak lebih longgar daripada lewat pendaftaran.
        if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
            json_response(['sukses' => false, 'pesan' => 'Format email tidak valid'], 400);
        }
        if (mb_strlen($nama) > 30) {
            json_response(['sukses' => false, 'pesan' => 'Nama maksimal 30 karakter'], 400);
        }
        if (mb_strlen($email) > 50) {
            json_response(['sukses' => false, 'pesan' => 'Email maksimal 50 karakter'], 400);
        }
        if (!preg_match('/^[0-9+\-\s()]{6,20}$/', $telepon)) {
            json_response(['sukses' => false, 'pesan' => 'Nomor telepon tidak valid'], 400);
        }
        if (mb_strlen($alamat) > 1000) {
            json_response(['sukses' => false, 'pesan' => 'Alamat maksimal 1000 karakter'], 400);
        }

        // Pastikan pelanggan ada.
        $stmt = $conn->prepare("SELECT id_pelanggan FROM pelanggan WHERE id_pelanggan = ?");
        $stmt->bind_param('i', $id);
        $stmt->execute();
        if ($stmt->get_result()->num_rows === 0) {
            $stmt->close();
            json_response(['sukses' => false, 'pesan' => 'Pelanggan tidak ditemukan'], 404);
        }
        $stmt->close();

        // Cegah bentrok email dengan akun lain. Tanpa ini, UPDATE akan gagal
        // karena kolom email UNIQUE dan aplikasi hanya menerima error 500.
        $stmt = $conn->prepare("SELECT id_pelanggan FROM pelanggan WHERE email = ? AND id_pelanggan <> ?");
        $stmt->bind_param('si', $email, $id);
        $stmt->execute();
        if ($stmt->get_result()->num_rows > 0) {
            $stmt->close();
            json_response(['sukses' => false, 'pesan' => 'Email sudah dipakai akun lain'], 409);
        }
        $stmt->close();

        $stmt = $conn->prepare("UPDATE pelanggan SET nama=?, email=?, no_telepon=?, alamat=? WHERE id_pelanggan=?");
        $stmt->bind_param('ssssi', $nama, $email, $telepon, $alamat, $id);
        if (!$stmt->execute()) {
            $stmt->close();
            json_response(['sukses' => false, 'pesan' => 'Gagal menyimpan perubahan'], 500);
        }
        $stmt->close();

        // Kembalikan data terbaru supaya aplikasi menyimpan sesi dari sumber
        // kebenaran, bukan dari teks yang diketik pengguna.
        $stmt = $conn->prepare("SELECT " . KOLOM_PROFIL . " FROM pelanggan WHERE id_pelanggan = ?");
        $stmt->bind_param('i', $id);
        $stmt->execute();
        $row = $stmt->get_result()->fetch_assoc();
        $stmt->close();
        $row['id_pelanggan'] = (int)$row['id_pelanggan'];

        json_response(['sukses' => true, 'pesan' => 'Profil berhasil diperbarui', 'pelanggan' => $row]);

    case 'password':
        // PUT /api/auth.php?action=password&id_pelanggan=N  body: {password_lama, password_baru}
        $id = (int)($_GET['id_pelanggan'] ?? 0);
        require_fields($data, ['password_lama', 'password_baru']);
        if (strlen($data['password_baru']) < 8) {
            json_response(['sukses' => false, 'pesan' => 'Password baru minimal 8 karakter'], 400);
        }
        $stmt = $conn->prepare("SELECT password FROM pelanggan WHERE id_pelanggan = ?");
        $stmt->bind_param('i', $id);
        $stmt->execute();
        $row = $stmt->get_result()->fetch_assoc();
        $stmt->close();
        if (!$row || !password_verify($data['password_lama'], $row['password'])) {
            json_response(['sukses' => false, 'pesan' => 'Password lama salah'], 401);
        }
        $hash = password_hash($data['password_baru'], PASSWORD_DEFAULT);
        $stmt = $conn->prepare("UPDATE pelanggan SET password=? WHERE id_pelanggan=?");
        $stmt->bind_param('si', $hash, $id);
        $stmt->execute();
        $stmt->close();
        json_response(['sukses' => true, 'pesan' => 'Password berhasil diubah']);

    default:
        json_response(['sukses' => false, 'pesan' => 'Aksi tidak dikenal'], 404);
}
