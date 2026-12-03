<?php
// Menyajikan file gambar dari folder uploads (produk & bukti pembayaran)
// GET /api/uploads.php?file=produk/xxx.jpg
$file = $_GET['file'] ?? '';
if ($file === '' || !preg_match('/^(produk|bukti)\/[A-Za-z0-9._-]+$/', $file)) {
    http_response_code(404);
    exit('Not found');
}
$path = __DIR__ . '/../uploads/' . $file;
if (!is_file($path)) {
    http_response_code(404);
    exit('Not found');
}
$ext = strtolower(pathinfo($path, PATHINFO_EXTENSION));
$mime = ['jpg' => 'image/jpeg', 'jpeg' => 'image/jpeg', 'png' => 'image/png', 'webp' => 'image/webp'][$ext] ?? 'application/octet-stream';
header('Content-Type: ' . $mime);
header('Content-Length: ' . filesize($path));
readfile($path);
