<?php
// Skrip diagnosis sementara: cek versi file & tes INSERT ke tabel keranjang
// Hapus file ini setelah selesai diagnosis.
require_once __DIR__ . '/../config/database.php';
header('Content-Type: text/plain');

$isi = file_get_contents(__DIR__ . '/keranjang.php');
echo "Ukuran keranjang.php: " . strlen($isi) . " bytes\n";
echo "Penanda versi terbaru (cast int): " . (strpos($isi, 'mysqli mengembalikan semua kolom sebagai string') !== false ? "ADA (versi baru)" : "TIDAK ADA (versi lama!)") . "\n\n";

// Tes INSERT langsung
$stmt = $conn->prepare("INSERT INTO keranjang (id_pelanggan, id_produk, id_varian, jumlah) VALUES (1, 1, NULL, 10)");
if ($stmt->execute()) {
    echo "INSERT LANGSUNG: BERHASIL (id_keranjang = " . $conn->insert_id . ")\n";
} else {
    echo "INSERT LANGSUNG: GAGAL - " . $stmt->error . "\n";
}
$stmt->close();

// Tes INSERT lewat logika yang sama dengan keranjang.php (id_varian null via bind)
$id_pelanggan = 1; $id_produk = 1; $id_varian = null; $jumlah = 10;
$stmt = $conn->prepare("INSERT INTO keranjang (id_pelanggan, id_produk, id_varian, jumlah) VALUES (?, ?, ?, ?)");
$stmt->bind_param('iiii', $id_pelanggan, $id_produk, $id_varian, $jumlah);
if ($stmt->execute()) {
    echo "INSERT VIA BIND (seperti keranjang.php): BERHASIL (id_keranjang = " . $conn->insert_id . ")\n";
} else {
    echo "INSERT VIA BIND: GAGAL - " . $stmt->error . "\n";
}
$stmt->close();

// Bersihkan data tes
$conn->query("DELETE FROM keranjang WHERE id_pelanggan = 1 AND id_produk = 1 AND jumlah = 10");
$res = $conn->query("SELECT COUNT(*) AS c FROM keranjang");
echo "Isi tabel keranjang sekarang: " . $res->fetch_assoc()['c'] . " baris\n";
