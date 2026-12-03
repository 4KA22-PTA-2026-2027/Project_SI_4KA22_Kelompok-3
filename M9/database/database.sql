-- ============================================================
-- Database Aplikasi E-Catalog & Pemesanan Produk
-- PT Elite Sigmatech Industri
-- Sesi 9 tabel sesuai SDD (Bab 5.2/5.3)
-- Jalankan di phpMyAdmin (XAMPP): Import -> pilih file ini
-- ============================================================

CREATE DATABASE IF NOT EXISTS elite_sigmatech
  DEFAULT CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE elite_sigmatech;

-- Matikan pengecekan foreign key sementara agar import data awal tidak gagal
SET FOREIGN_KEY_CHECKS = 0;
SET SQL_MODE = 'NO_AUTO_VALUE_ON_ZERO';

-- 1. Tabel Kategori
CREATE TABLE IF NOT EXISTS kategori (
  id_kategori INT(11) NOT NULL AUTO_INCREMENT,
  id_admin INT(11) DEFAULT NULL,
  nama_kategori VARCHAR(100) NOT NULL,
  deskripsi TEXT,
  PRIMARY KEY (id_kategori)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 2. Tabel Sub Kategori
CREATE TABLE IF NOT EXISTS subkategori (
  id_subkategori INT(11) NOT NULL AUTO_INCREMENT,
  id_kategori INT(11) NOT NULL,
  nama_subkategori VARCHAR(100) NOT NULL,
  PRIMARY KEY (id_subkategori),
  FOREIGN KEY (id_kategori) REFERENCES kategori(id_kategori) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 3. Tabel Admin
CREATE TABLE IF NOT EXISTS admin (
  id_admin INT(11) NOT NULL AUTO_INCREMENT,
  nama_admin VARCHAR(30) NOT NULL,
  nama_pengguna VARCHAR(50) NOT NULL UNIQUE,
  kata_sandi VARCHAR(255) NOT NULL,
  peran VARCHAR(30) DEFAULT 'admin',
  PRIMARY KEY (id_admin)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 4. Tabel Pelanggan
CREATE TABLE IF NOT EXISTS pelanggan (
  id_pelanggan INT(11) NOT NULL AUTO_INCREMENT,
  nama VARCHAR(30) NOT NULL,
  email VARCHAR(50) NOT NULL UNIQUE,
  no_telepon VARCHAR(20) NOT NULL,
  password VARCHAR(255) NOT NULL,
  alamat TEXT,
  PRIMARY KEY (id_pelanggan)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 5. Tabel Produk
CREATE TABLE IF NOT EXISTS produk (
  id_produk INT(11) NOT NULL AUTO_INCREMENT,
  id_subkategori INT(11) NOT NULL,
  id_admin INT(11) DEFAULT NULL,
  nama_produk VARCHAR(150) NOT NULL,
  deskripsi TEXT,
  spesifikasi TEXT,
  harga DECIMAL(15,2) NOT NULL DEFAULT 0,
  gambar VARCHAR(255) DEFAULT NULL,
  status_tersedia TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (id_produk),
  FOREIGN KEY (id_subkategori) REFERENCES subkategori(id_subkategori)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 6. Tabel Varian Produk
CREATE TABLE IF NOT EXISTS varian_produk (
  id_varian INT(11) NOT NULL AUTO_INCREMENT,
  id_produk INT(11) NOT NULL,
  ukuran VARCHAR(50),
  panjang VARCHAR(50),
  warna_finishing VARCHAR(50),
  PRIMARY KEY (id_varian),
  FOREIGN KEY (id_produk) REFERENCES produk(id_produk) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 7. Tabel Pesanan
CREATE TABLE IF NOT EXISTS pesanan (
  no_pesanan VARCHAR(30) NOT NULL,
  id_pelanggan INT(11) NOT NULL,
  id_admin INT(11) DEFAULT NULL,
  tanggal_pesanan DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  nama_penerima VARCHAR(30) NOT NULL,
  kontak_pelanggan VARCHAR(20) NOT NULL,
  alamat_pengiriman TEXT NOT NULL,
  metode_pengiriman VARCHAR(30) DEFAULT 'JNT Cargo',
  catatan TEXT,
  total_pesanan DECIMAL(15,2) NOT NULL DEFAULT 0,
  batas_pembayaran DATETIME DEFAULT NULL,
  status_pesanan VARCHAR(30) NOT NULL DEFAULT 'Menunggu Pembayaran',
  nomor_resi VARCHAR(50) DEFAULT NULL,
  PRIMARY KEY (no_pesanan),
  FOREIGN KEY (id_pelanggan) REFERENCES pelanggan(id_pelanggan),
  FOREIGN KEY (id_admin) REFERENCES admin(id_admin)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 8. Tabel Detail Pesanan
CREATE TABLE IF NOT EXISTS detail_pesanan (
  id_detail INT(11) NOT NULL AUTO_INCREMENT,
  no_pesanan VARCHAR(30) NOT NULL,
  id_produk INT(11) NOT NULL,
  id_varian INT(11) DEFAULT NULL,
  jumlah INT(11) NOT NULL,
  harga_saat_pesan DECIMAL(15,2) NOT NULL DEFAULT 0,
  PRIMARY KEY (id_detail),
  FOREIGN KEY (no_pesanan) REFERENCES pesanan(no_pesanan) ON DELETE CASCADE,
  FOREIGN KEY (id_produk) REFERENCES produk(id_produk)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 9. Tabel Pembayaran
CREATE TABLE IF NOT EXISTS pembayaran (
  id_pembayaran INT(11) NOT NULL AUTO_INCREMENT,
  no_pesanan VARCHAR(30) NOT NULL,
  tanggal_upload DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  bukti_pembayaran VARCHAR(255) NOT NULL,
  status_pembayaran VARCHAR(30) NOT NULL DEFAULT 'Menunggu Verifikasi',
  id_admin_verifikator INT(11) DEFAULT NULL,
  waktu_verifikasi DATETIME DEFAULT NULL,
  keterangan VARCHAR(255) DEFAULT NULL,
  PRIMARY KEY (id_pembayaran),
  FOREIGN KEY (no_pesanan) REFERENCES pesanan(no_pesanan) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 10. Tabel Keranjang (pendukung KF-05)
CREATE TABLE IF NOT EXISTS keranjang (
  id_keranjang INT(11) NOT NULL AUTO_INCREMENT,
  id_pelanggan INT(11) NOT NULL,
  id_produk INT(11) NOT NULL,
  id_varian INT(11) DEFAULT NULL,
  jumlah INT(11) NOT NULL DEFAULT 1,
  PRIMARY KEY (id_keranjang),
  FOREIGN KEY (id_pelanggan) REFERENCES pelanggan(id_pelanggan) ON DELETE CASCADE,
  FOREIGN KEY (id_produk) REFERENCES produk(id_produk) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 11. Tabel Notifikasi (pendukung KF-11)
CREATE TABLE IF NOT EXISTS notifikasi (
  id_notifikasi INT(11) NOT NULL AUTO_INCREMENT,
  id_pelanggan INT(11) NOT NULL,
  no_pesanan VARCHAR(30) DEFAULT NULL,
  pesan VARCHAR(255) NOT NULL,
  sudah_dibaca TINYINT(1) NOT NULL DEFAULT 0,
  waktu DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_notifikasi),
  FOREIGN KEY (id_pelanggan) REFERENCES pelanggan(id_pelanggan) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- DATA AWAL (SEED)
-- ============================================================

-- Admin default: username "admin", password "admin123" (bcrypt hash)
INSERT INTO admin (nama_admin, nama_pengguna, kata_sandi, peran) VALUES
('Admin Gudang', 'admin', '$2y$10$5EVwuY.GzehYdkivEvHkGOlZma08XeRoxC6LuaKVQLKLKfzNw5mSG', 'superadmin')
ON DUPLICATE KEY UPDATE nama_pengguna=nama_pengguna;

-- 6 Kategori (SRS 7.1)
INSERT INTO kategori (nama_kategori, deskripsi) VALUES
('Komoditi', 'Berbagai material aluminium seperti Pipa, Siku, Hollow, U Channel, Plat Strip, dan Showcase.'),
('Karoseri', 'Produk untuk kebutuhan pembuatan dan konstruksi box kendaraan: Box Aluminium, Box Freezer, Wing Box.'),
('Arsitektural', 'Produk untuk konstruksi dan interior bangunan seperti kusen, pintu, dan jendela.'),
('Industri', 'Material aluminium untuk kebutuhan industri dan fabrikasi.'),
('Hard Case', 'Material dan komponen pembuatan box hard case, koper peralatan, dan pelindung sound system.'),
('Plat', 'Plat aluminium, besi, stainless, galvalum, dan galvanil dalam berbagai ukuran.');

-- Subkategori per kategori
INSERT INTO subkategori (id_kategori, nama_subkategori) VALUES
(1,'Pipa Aluminium'),(1,'Hollow Aluminium'),(1,'Siku Aluminium'),(1,'U Channel'),
(2,'Box Aluminium'),(2,'Box Freezer'),(2,'Wing Box'),
(3,'Kusen'),(3,'Swing Door'),(3,'Jendela'),(3,'Sliding Door'),(3,'Sliding Window'),
(4,'Profil Industri'),
(5,'List L'),(5,'List M'),
(6,'Plat Aluminium'),(6,'Plat Besi'),(6,'Plat Stainless');

-- Produk contoh
INSERT INTO produk (id_subkategori, id_admin, nama_produk, deskripsi, spesifikasi, harga, status_tersedia) VALUES
(1,1,'Pipa Aluminium 1x1 mm','Pipa aluminium persegi untuk rangka dan konstruksi ringan.','Diameter 1x1 inch, tebal 1 mm, panjang 4 meter.', 45000, 1),
(1,1,'Pipa Aluminium 2x2 mm','Pipa aluminium persegi ukuran 2x2 untuk kusen dan partisi.','Diameter 2x2 inch, tebal 1.2 mm, panjang 4 meter.', 85000, 1),
(2,1,'Hollow Aluminium 4x4','Hollow aluminium galvalum untuk rangka plafon dan dinding.','Ukuran 4x4 cm, tebal 0.8 mm, panjang 4 meter.', 62000, 1),
(3,1,'Siku Aluminium 20x20','Siku aluminium sudut sama sisi untuk aksesoris konstruksi.','20x20 mm, tebal 1.5 mm, panjang 4 meter.', 38000, 1),
(5,1,'Box Aluminium Karoseri','Aluminium sheet untuk box kendaraan karoseri.','Tebal 0.5 mm, lebar 1.2 m, panjang 4 meter.', 120000, 1),
(7,1,'Kusen Aluminium Sliding','Profil kusen aluminium untuk pintu dan jendela sliding.','Series 60, tebal 1.4 mm, panjang 5 meter.', 95000, 1),
(8,1,'Swing Door Aluminium','Pintu swing aluminium dengan finishing anodized.','Series 90, tebal 1.2 mm.', 750000, 1),
(9,1,'Jendela Aluminium Kaca','Rangka jendela aluminium plus kaca bening 3mm.','Series 40, kaca 3 mm.', 450000, 1),
(13,1,'List L Aluminium','List L aluminium untuk finishing hard case dan koper.','Tebal 0.8 mm, panjang 2.5 meter.', 15000, 1),
(16,1,'Plat Aluminium 1mm','Plat aluminium lembaran tebal 1 mm untuk berbagai kebutuhan.','Tebal 1 mm, ukuran 1.2x2.4 meter.', 180000, 1),
(17,1,'Plat Besi 1.2mm','Plat besi hitam lembaran tebal 1.2 mm.','Tebal 1.2 mm, ukuran 1.2x2.4 meter.', 95000, 1),
(18,1,'Plat Stainless 304','Plat stainless steel 304 untuk kebutuhan food grade.','Tebal 1 mm, ukuran 1.2x2.4 meter.', 320000, 1);

-- Varian contoh (id_produk 1-12 sesuai urutan INSERT produk di atas)
INSERT INTO varian_produk (id_produk, ukuran, panjang, warna_finishing) VALUES
(1,'1x1 inch','4 m','Silver'),(1,'1x1 inch','4 m','Hitam'),
(2,'2x2 inch','4 m','Silver'),
(3,'4x4 cm','4 m','Silver'),
(4,'20x20 mm','4 m','Silver'),(4,'20x20 mm','4 m','Putih'),
(6,'Series 60','5 m','Silver'),(6,'Series 60','5 m','Coklat'),
(7,'Series 90','Custom','Silver'),(8,'Series 40','Custom','Silver'),
(9,'0.8 mm','2.5 m','Silver'),
(10,'1 mm','1.2x2.4 m','Silver'),(11,'1.2 mm','1.2x2.4 m','Hitam'),(12,'1 mm','1.2x2.4 m','Silver');

-- Pelanggan contoh: password "pelanggan123"
INSERT INTO pelanggan (nama, email, no_telepon, password, alamat) VALUES
('Budi Santoso', 'budi@example.com', '081234567890', '$2y$10$/zjIDxxFikma46tC56TZ0OxTcQ0fwRq9EvjN27Tqd4XsBpM9Xlv6m', 'Jl. Contoh No. 123, Jakarta Timur');

-- ============================================================
-- DATA PESANAN CONTOH (untuk halaman Pesanan & dashboard admin)
-- ============================================================

-- Pesanan 1: sudah selesai
INSERT INTO pesanan (no_pesanan, id_pelanggan, tanggal_pesanan, nama_penerima, kontak_pelanggan, alamat_pengiriman, metode_pengiriman, total_pesanan, batas_pembayaran, status_pesanan, nomor_resi) VALUES
('ESI-20261101-0001', 1, '2026-11-01 09:15:00', 'Budi Santoso', '081234567890', 'Jl. Contoh No. 123, Jakarta Timur', 'JNT Cargo', 450000, '2026-11-02 09:15:00', 'Selesai', 'JNT1234567890');

INSERT INTO detail_pesanan (no_pesanan, id_produk, jumlah, harga_saat_pesan) VALUES
('ESI-20261101-0001', 1, 10, 45000);

INSERT INTO pembayaran (no_pesanan, tanggal_upload, bukti_pembayaran, status_pembayaran, id_admin_verifikator, waktu_verifikasi) VALUES
('ESI-20261101-0001', '2026-11-01 10:00:00', 'bukti_contoh_1.jpg', 'Terkonfirmasi', 1, '2026-11-01 11:30:00');

-- Pesanan 2: sedang dikirim
INSERT INTO pesanan (no_pesanan, id_pelanggan, tanggal_pesanan, nama_penerima, kontak_pelanggan, alamat_pengiriman, metode_pengiriman, total_pesanan, batas_pembayaran, status_pesanan, nomor_resi) VALUES
('ESI-20261115-0002', 1, '2026-11-15 14:20:00', 'Budi Santoso', '081234567890', 'Jl. Contoh No. 123, Jakarta Timur', 'Company Delivery', 170000, '2026-11-16 14:20:00', 'Dikirim', 'ESI-DEL-00042');

INSERT INTO detail_pesanan (no_pesanan, id_produk, jumlah, harga_saat_pesan) VALUES
('ESI-20261115-0002', 3, 10, 62000),
('ESI-20261115-0002', 4, 2, 38000);

INSERT INTO pembayaran (no_pesanan, tanggal_upload, bukti_pembayaran, status_pembayaran, id_admin_verifikator, waktu_verifikasi) VALUES
('ESI-20261115-0002', '2026-11-15 15:00:00', 'bukti_contoh_2.jpg', 'Terkonfirmasi', 1, '2026-11-15 16:45:00');

-- Pesanan 3: sedang diproses
INSERT INTO pesanan (no_pesanan, id_pelanggan, tanggal_pesanan, nama_penerima, kontak_pelanggan, alamat_pengiriman, metode_pengiriman, total_pesanan, batas_pembayaran, status_pesanan) VALUES
('ESI-20261120-0003', 1, '2026-11-20 10:05:00', 'Budi Santoso', '081234567890', 'Jl. Contoh No. 123, Jakarta Timur', 'Pickup', 750000, '2026-11-21 10:05:00', 'Diproses');

INSERT INTO detail_pesanan (no_pesanan, id_produk, jumlah, harga_saat_pesan) VALUES
('ESI-20261120-0003', 7, 1, 750000);

INSERT INTO pembayaran (no_pesanan, tanggal_upload, bukti_pembayaran, status_pembayaran, id_admin_verifikator, waktu_verifikasi) VALUES
('ESI-20261120-0003', '2026-11-20 11:00:00', 'bukti_contoh_3.jpg', 'Terkonfirmasi', 1, '2026-11-20 13:10:00');

-- Pesanan 4: menunggu pembayaran
INSERT INTO pesanan (no_pesanan, id_pelanggan, tanggal_pesanan, nama_penerima, kontak_pelanggan, alamat_pengiriman, metode_pengiriman, total_pesanan, batas_pembayaran, status_pesanan) VALUES
('ESI-20261122-0004', 1, '2026-11-22 08:40:00', 'Budi Santoso', '081234567890', 'Jl. Contoh No. 123, Jakarta Timur', 'JNT Cargo', 120000, '2026-11-23 08:40:00', 'Menunggu Pembayaran');

INSERT INTO detail_pesanan (no_pesanan, id_produk, jumlah, harga_saat_pesan) VALUES
('ESI-20261122-0004', 5, 1, 120000);

-- Notifikasi untuk pelanggan contoh
INSERT INTO notifikasi (id_pelanggan, no_pesanan, pesan) VALUES
(1, 'ESI-20261101-0001', 'Status pesanan ESI-20261101-0001 diperbarui menjadi Selesai. Terima kasih sudah berbelanja.'),
(1, 'ESI-20261115-0002', 'Status pesanan ESI-20261115-0002 diperbarui menjadi Dikirim. No. resi: ESI-DEL-00042'),
(1, 'ESI-20261120-0003', 'Pembayaran pesanan ESI-20261120-0003 telah dikonfirmasi. Pesanan sedang diproses.'),
(1, 'ESI-20261122-0004', 'Pesanan ESI-20261122-0004 berhasil dibuat. Silakan lakukan pembayaran sebelum 2026-11-23 08:40:00.');

-- Aktifkan kembali pengecekan foreign key
SET FOREIGN_KEY_CHECKS = 1;
