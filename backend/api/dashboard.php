<?php
// Admin: ringkasan dashboard
require_once __DIR__ . '/../config/database.php';

$jumlah_produk = (int)$conn->query("SELECT COUNT(*) c FROM produk")->fetch_assoc()['c'];
$jumlah_kategori = (int)$conn->query("SELECT COUNT(*) c FROM kategori")->fetch_assoc()['c'];
$jumlah_pesanan = (int)$conn->query("SELECT COUNT(*) c FROM pesanan")->fetch_assoc()['c'];
$pesanan_baru = (int)$conn->query("SELECT COUNT(*) c FROM pesanan WHERE status_pesanan = 'Menunggu Pembayaran'")->fetch_assoc()['c'];
$verif_menunggu = (int)$conn->query("SELECT COUNT(*) c FROM pembayaran WHERE status_pembayaran = 'Menunggu Verifikasi'")->fetch_assoc()['c'];
$pendapatan = (float)$conn->query("SELECT COALESCE(SUM(total_pesanan),0) t FROM pesanan WHERE status_pesanan IN ('Diproses','Dikirim','Selesai')")->fetch_assoc()['t'];

json_response([
    'sukses' => true,
    'dashboard' => [
        'jumlah_produk' => $jumlah_produk,
        'jumlah_kategori' => $jumlah_kategori,
        'jumlah_pesanan' => $jumlah_pesanan,
        'pesanan_menunggu_pembayaran' => $pesanan_baru,
        'pembayaran_menunggu_verifikasi' => $verif_menunggu,
        'pendapatan' => $pendapatan,
    ],
]);
