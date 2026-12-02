<?php
// Konfigurasi koneksi basis data MySQL
// Sesuai SDD 10.1: DBMS MySQL, diuji di XAMPP

$host = 'localhost';
$user = 'root';
$pass = '';
$dbname = 'elite_sigmatech';

$conn = new mysqli($host, $user, $pass, $dbname);

if ($conn->connect_error) {
    http_response_code(500);
    echo json_encode(['sukses' => false, 'pesan' => 'Koneksi basis data gagal: ' . $conn->connect_error]);
    exit;
}

$conn->set_charset('utf8mb4');

// Helper: kirim respons JSON
function json_response($data, $code = 200) {
    http_response_code($code);
    header('Content-Type: application/json; charset=utf-8');
    echo json_encode($data, JSON_UNESCAPED_UNICODE);
    exit;
}

// Helper: baca body JSON
function body_json() {
    $raw = file_get_contents('php://input');
    $data = json_decode($raw, true);
    return is_array($data) ? $data : [];
}

// Helper: validasi kolom wajib
function require_fields($data, $fields) {
    $missing = [];
    foreach ($fields as $f) {
        if (!isset($data[$f]) || (is_array($data[$f]) ? empty($data[$f]) : trim((string)$data[$f]) === '')) {
            $missing[] = $f;
        }
    }
    if ($missing) {
        json_response(['sukses' => false, 'pesan' => 'Data belum lengkap: ' . implode(', ', $missing)], 400);
    }
}

// Helper: buat nomor pesanan, contoh: ESI-20261123-0001
function buat_nomor_pesanan($conn) {
    $tanggal = date('Ymd');
    $prefix = "ESI-$tanggal-";
    $q = $conn->query("SELECT no_pesanan FROM pesanan WHERE no_pesanan LIKE '$prefix%' ORDER BY no_pesanan DESC LIMIT 1");
    if ($q && $q->num_rows > 0) {
        $last = $q->fetch_assoc()['no_pesanan'];
        $urut = (int)substr($last, -4) + 1;
    } else {
        $urut = 1;
    }
    return $prefix . str_pad($urut, 4, '0', STR_PAD_LEFT);
}

// Helper: tambah notifikasi pelanggan (KF-11)
function tambah_notifikasi($conn, $id_pelanggan, $no_pesanan, $pesan) {
    $stmt = $conn->prepare("INSERT INTO notifikasi (id_pelanggan, no_pesanan, pesan) VALUES (?, ?, ?)");
    $stmt->bind_param('iss', $id_pelanggan, $no_pesanan, $pesan);
    $stmt->execute();
    $stmt->close();
}
