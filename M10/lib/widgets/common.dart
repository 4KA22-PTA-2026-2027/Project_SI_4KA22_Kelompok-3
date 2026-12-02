import 'package:flutter/material.dart';
import '../main.dart';

/// Kumpulan komponen yang dipakai lintas layar, mengikuti desain
/// "ELITE SIGMATECH INDUSTRY": app bar putih, bottom nav dengan indikator
/// biru pendek, FAB WhatsApp hijau, kartu putih radius 16, dan toast gelap.

// ---------------------------------------------------------------- App bar
/// App bar putih: tombol kembali bulat di kiri, judul tebal di tengah,
/// aksi opsional di kanan (mis. ikon keranjang dengan badge).
class AppBarPutih extends StatelessWidget implements PreferredSizeWidget {
  final String judul;
  final Color warnaJudul;
  final List<Widget> aksi;
  final bool tampilkanKembali;
  final bool tampilkanGaris;

  const AppBarPutih({
    super.key,
    required this.judul,
    this.warnaJudul = AppColors.teksGelap,
    this.aksi = const [],
    this.tampilkanKembali = true,
    this.tampilkanGaris = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      automaticallyImplyLeading: false,
      shape: tampilkanGaris
          ? const Border(bottom: BorderSide(color: AppColors.abuGaris))
          : null,
      leading: tampilkanKembali
          ? IconButton(
              icon: const Icon(Icons.chevron_left,
                  size: 28, color: AppColors.teksGelap),
              onPressed: () => Navigator.of(context).maybePop(),
            )
          : null,
      title: Text(
        judul,
        style: TextStyle(
            fontSize: 18, fontWeight: FontWeight.w700, color: warnaJudul),
      ),
      actions: aksi,
    );
  }
}

/// Tombol ikon keranjang dengan badge biru berisi jumlah item.
class AksiKeranjang extends StatelessWidget {
  final int jumlah;
  final VoidCallback onTap;
  const AksiKeranjang({super.key, required this.jumlah, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.shopping_cart_outlined,
              size: 22, color: AppColors.teksGelap),
          onPressed: onTap,
        ),
        if (jumlah > 0)
          Positioned(
            right: 6,
            top: 8,
            child: Container(
              constraints: const BoxConstraints(minWidth: 17),
              height: 17,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: AppColors.biru,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Center(
                child: Text(
                  '$jumlah',
                  style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ------------------------------------------------------------ Bottom nav
/// Bottom navigation putih 4 tab dengan indikator biru pendek di atas ikon
/// aktif. `onTap` menerima indeks tab.
class BottomNavElite extends StatelessWidget {
  final int indeks;
  final ValueChanged<int> onTap;
  final VoidCallback? onKeranjang;

  const BottomNavElite({
    super.key,
    required this.indeks,
    required this.onTap,
    this.onKeranjang,
  });

  static const _item = <_ItemNav>[
    _ItemNav(Icons.home_outlined, Icons.home_rounded, 'Home'),
    _ItemNav(Icons.grid_view_outlined, Icons.grid_view_rounded, 'Katalog'),
    _ItemNav(Icons.inventory_2_outlined, Icons.inventory_2_rounded, 'Pesanan'),
    _ItemNav(Icons.person_outline, Icons.person_rounded, 'Profil'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Divider(height: 1, color: AppColors.abuGaris),
            SizedBox(
              height: 62,
              child: Row(
                children: List.generate(_item.length, (i) {
                  final aktif = i == indeks;
                  final warna = aktif ? AppColors.biru : AppColors.teksAbu;
                  return Expanded(
                    child: InkWell(
                      onTap: () => onTap(i),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 20,
                            height: 3,
                            margin: const EdgeInsets.only(bottom: 7),
                            decoration: BoxDecoration(
                              color: aktif
                                  ? AppColors.biru
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          Icon(
                            aktif ? _item[i].ikonAktif : _item[i].ikon,
                            size: 22,
                            color: warna,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _item[i].label,
                            style: TextStyle(
                              fontSize: 10.5,
                              color: warna,
                              fontWeight: aktif
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Data satu tab bottom navigation.
class _ItemNav {
  final IconData ikon;
  final IconData ikonAktif;
  final String label;
  const _ItemNav(this.ikon, this.ikonAktif, this.label);
}

// ------------------------------------------------------------ Header brand
/// Header navy dengan lencana Σ metalik dan wordmark serif dua baris.
/// Dipakai oleh layar Login dan Register.
class HeaderBrand extends StatelessWidget {
  final String tagline;
  final double tinggi;
  const HeaderBrand({
    super.key,
    this.tagline = 'Aluminium solutions, delivered.',
    this.tinggi = 250,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: tinggi,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(28, 56, 28, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0B1526), Color(0xFF080F1C)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                'Σ',
                style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: 40,
                  height: 1,
                  color: Color(0xFFB9C6DA),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ELITE SIGMATECH',
                        style: gayaDisplay(20, spasi: 1.1, tinggi: 1.2)),
                    Text('INDUSTRI',
                        style: gayaDisplay(20, spasi: 1.1, tinggi: 1.2)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(tagline,
              style: const TextStyle(
                  fontSize: 14, color: Color(0xFF9AA7BD), height: 1.5)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------- Kartu produk
/// Kartu produk untuk grid 2 kolom (dipakai Katalog dan Daftar Produk).
class KartuProduk extends StatelessWidget {
  final String nama;
  final String kode;
  final String? kategori;
  final String gambar;
  final bool tersedia;
  final VoidCallback onDetail;
  final VoidCallback? onKeranjang;

  const KartuProduk({
    super.key,
    required this.nama,
    required this.kode,
    this.kategori,
    required this.gambar,
    this.tersedia = true,
    required this.onDetail,
    this.onKeranjang,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.abuGaris),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(15)),
              child: GambarProduk(
                url: gambar,
                ikon: Icons.view_in_ar_outlined,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (kategori != null && kategori!.isNotEmpty)
                  Text(
                    kategori!.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: gayaKicker(10.5,
                        warna: AppColors.biru, spasi: 1.1),
                  ),
                const SizedBox(height: 4),
                Text(
                  nama,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 14.5,
                      height: 1.3,
                      fontWeight: FontWeight.w700,
                      color: AppColors.teksGelap),
                ),
                const SizedBox(height: 3),
                Text(
                  kode,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 12.5, color: AppColors.teksAbu),
                ),
                const SizedBox(height: 8),
                BadgeTersedia(tersedia: tersedia),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 40,
                        child: OutlinedButton(
                          onPressed: onDetail,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.teksGelap,
                            side:
                                const BorderSide(color: AppColors.abuBatas),
                            minimumSize: const Size(0, 40),
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(9)),
                            textStyle: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600),
                          ),
                          child: const Text('Detail'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: onKeranjang ?? onDetail,
                      borderRadius: BorderRadius.circular(9),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(9),
                          border:
                              Border.all(color: AppColors.abuBatas),
                        ),
                        child: const Icon(Icons.shopping_cart_outlined,
                            size: 17, color: AppColors.teksGelap),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Gambar produk dari API, dengan placeholder ikon bila kosong/gagal.
class GambarProduk extends StatelessWidget {
  final String url;
  final IconData ikon;
  final BoxFit fit;
  const GambarProduk({
    super.key,
    required this.url,
    this.ikon = Icons.image_outlined,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return _kosong();
    return Image.network(
      url,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (c, child, progres) =>
          progres == null ? child : _kosong(),
      errorBuilder: (c, e, s) => _kosong(),
    );
  }

  Widget _kosong() {
    return Container(
      color: const Color(0xFFF2F4F7),
      child: Center(
        child: Icon(ikon, size: 30, color: const Color(0xFFB6BEC9)),
      ),
    );
  }
}

// ------------------------------------------------------------ Header navy
/// Blok header navy untuk layar beranda: logo kecil, nama brand, aksi kanan.
class HeaderBeranda extends StatelessWidget {
  final List<Widget> aksi;
  const HeaderBeranda({super.key, this.aksi = const []});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text(
          'Σ',
          style: TextStyle(
              fontFamily: 'serif',
              fontSize: 30,
              height: 1,
              color: Color(0xFFB9C6DA)),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ELITE SIGMATECH',
                style: gayaDisplay(15, spasi: 0.9, tinggi: 1.2)),
            const Text('INDUSTRY',
                style: TextStyle(
                    fontSize: 9.5,
                    letterSpacing: 2.2,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF8C9AB0))),
          ],
        ),
        const Spacer(),
        ...aksi,
      ],
    );
  }
}

/// Tombol ikon kotak tembus pandang untuk di atas header navy.
class TombolIkonNavy extends StatelessWidget {
  final IconData ikon;
  final VoidCallback? onTap;
  final int badge;
  const TombolIkonNavy({
    super.key,
    required this.ikon,
    this.onTap,
    this.badge = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 42,
            height: 42,
            margin: const EdgeInsets.only(left: 8),
            decoration: BoxDecoration(
              color: AppColors.navyTile,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(ikon, size: 19, color: Colors.white),
          ),
        ),
        if (badge > 0)
          Positioned(
            right: -4,
            top: -4,
            child: Container(
              constraints: const BoxConstraints(minWidth: 18),
              height: 18,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: AppColors.biru,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AppColors.navy, width: 1.5),
              ),
              child: Center(
                child: Text('$badge',
                    style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1)),
              ),
            ),
          ),
      ],
    );
  }
}

// ------------------------------------------------------------ Sheet filter
/// Kerangka bottom sheet putih dengan handle dan tombol tutup bulat.
class SheetPutih extends StatelessWidget {
  final String judul;
  final Widget anak;
  const SheetPutih({super.key, required this.judul, required this.anak});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 18),
              decoration: BoxDecoration(
                color: const Color(0xFFD8DCE2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Text(judul,
                    style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: AppColors.teksGelap)),
              ),
              InkWell(
                onTap: () => Navigator.of(context).pop(),
                customBorder: const CircleBorder(),
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
                    color: AppColors.abuIsi,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close,
                      size: 20, color: AppColors.teksGelap),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          anak,
        ],
      ),
    );
  }
}

// ------------------------------------------------------------ Baris info
/// Baris dua kolom: label abu di kiri, nilai di kanan.
class BarisInfo extends StatelessWidget {
  final String label;
  final Widget nilai;
  final EdgeInsetsGeometry padding;
  const BarisInfo({
    super.key,
    required this.label,
    required this.nilai,
    this.padding = const EdgeInsets.symmetric(vertical: 7),
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(label,
                style: const TextStyle(
                    fontSize: 14.5, color: AppColors.teksAbu)),
          ),
          const SizedBox(width: 12),
          nilai,
        ],
      ),
    );
  }
}

/// Teks nilai tebal untuk [BarisInfo].
class NilaiInfo extends StatelessWidget {
  final String teks;
  final Color warna;
  final double ukuran;
  const NilaiInfo(
    this.teks, {
    super.key,
    this.warna = AppColors.teksGelap,
    this.ukuran = 14.5,
  });

  @override
  Widget build(BuildContext context) {
    return Text(teks,
        textAlign: TextAlign.right,
        style: TextStyle(
            fontSize: ukuran, fontWeight: FontWeight.w700, color: warna));
  }
}

// ---------------------------------------------------------------- FAB WA

/// Tombol WhatsApp bulat hijau dengan cincin putih.
class FabWa extends StatelessWidget {
  final VoidCallback? onTap;
  final double bawah;
  const FabWa({super.key, this.onTap, this.bawah = 16});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 20,
      bottom: bawah,
      child: InkWell(
        onTap: onTap ?? () {},
        customBorder: const CircleBorder(),
        child: Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.hijau,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x33000000), blurRadius: 12, offset: Offset(0, 4)),
            ],
          ),
          child: const Center(
            child: Text('WA',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Colors.white)),
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------------------- Kartu
/// Kartu putih radius 16 dengan garis tipis opsional.
class KartuPutih extends StatelessWidget {
  final Widget anak;
  final EdgeInsetsGeometry padding;
  final Color warna;
  final double radius;
  final bool bergaris;
  final VoidCallback? onTap;

  const KartuPutih({
    super.key,
    required this.anak,
    this.padding = const EdgeInsets.all(18),
    this.warna = Colors.white,
    this.radius = 16,
    this.bergaris = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isi = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: warna,
        borderRadius: BorderRadius.circular(radius),
        border: bergaris ? Border.all(color: AppColors.abuGaris) : null,
      ),
      child: anak,
    );
    if (onTap == null) return isi;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(radius),
      child: isi,
    );
  }
}

/// Kotak ikon biru pucat (dipakai untuk tile ikon di judul kartu).
class TileIkon extends StatelessWidget {
  final IconData ikon;
  final double ukuran;
  final Color latar;
  final Color warna;
  const TileIkon({
    super.key,
    required this.ikon,
    this.ukuran = 44,
    this.latar = AppColors.biruMuda,
    this.warna = AppColors.biru,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(ikon, size: ukuran * 0.46, color: warna),
    );
  }
}

// --------------------------------------------------------------- Teks
/// Judul bagian dengan aksi "Lihat semua ›" opsional.
class JudulBagian extends StatelessWidget {
  final String judul;
  final String? aksi;
  final VoidCallback? onAksi;
  const JudulBagian({super.key, required this.judul, this.aksi, this.onAksi});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(judul,
            style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.teksGelap)),
        if (aksi != null)
          GestureDetector(
            onTap: onAksi,
            child: Row(
              children: [
                Text(aksi!,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.biru)),
                const SizedBox(width: 2),
                const Icon(Icons.chevron_right,
                    size: 16, color: AppColors.biru),
              ],
            ),
          ),
      ],
    );
  }
}

/// Label kecil kapital di atas kartu navy.
class Kicker extends StatelessWidget {
  final String teks;
  final Color warna;
  final double ukuran;
  final double spasi;
  const Kicker(this.teks,
      {super.key,
      this.warna = AppColors.biruPucat,
      this.ukuran = 12,
      this.spasi = 1.5});

  @override
  Widget build(BuildContext context) {
    return Text(
      teks.toUpperCase(),
      style: TextStyle(
        fontSize: ukuran,
        fontWeight: FontWeight.w700,
        letterSpacing: spasi,
        color: warna,
      ),
    );
  }
}

// --------------------------------------------------------------- Input
/// Label tebal kecil di atas field.
class LabelField extends StatelessWidget {
  final String teks;
  const LabelField(this.teks, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(teks,
          style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.teksGelap)),
    );
  }
}

/// Kolom pencarian berbentuk pil.
class PillCari extends StatelessWidget {
  final String hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final bool bisaDiketik;
  final Color latar;
  final Color? batas;

  const PillCari({
    super.key,
    this.hint = 'Cari produk aluminium...',
    this.controller,
    this.onSubmitted,
    this.onTap,
    this.bisaDiketik = true,
    this.latar = Colors.white,
    this.batas,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.circular(999),
        border: batas != null ? Border.all(color: batas!) : null,
        boxShadow: latar == Colors.white
            ? const [
                BoxShadow(
                    color: Color(0x0F000000),
                    blurRadius: 12,
                    offset: Offset(0, 4))
              ]
            : null,
      ),
      child: Row(
        children: [
          const SizedBox(width: 18),
          const Icon(Icons.search, size: 20, color: AppColors.teksAbu),
          const SizedBox(width: 10),
          Expanded(
            child: bisaDiketik
                ? TextField(
                    controller: controller,
                    onSubmitted: onSubmitted,
                    textInputAction: TextInputAction.search,
                    style: const TextStyle(
                        fontSize: 15, color: AppColors.teksGelap),
                    decoration: InputDecoration(
                      hintText: hint,
                      hintStyle: const TextStyle(
                          fontSize: 15, color: AppColors.teksAbu),
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  )
                : GestureDetector(
                    onTap: onTap,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(hint,
                          style: const TextStyle(
                              fontSize: 15, color: AppColors.teksAbu)),
                    ),
                  ),
          ),
          const SizedBox(width: 16),
        ],
      ),
    );
  }
}

// --------------------------------------------------------------- Chip
/// Chip pilihan berbentuk pil.
class ChipPil extends StatelessWidget {
  final String teks;
  final bool aktif;
  final VoidCallback? onTap;
  final IconData? ikon;
  const ChipPil({
    super.key,
    required this.teks,
    this.aktif = false,
    this.onTap,
    this.ikon,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: aktif ? AppColors.biruLembut : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
              color: aktif ? AppColors.biru : AppColors.abuBatas,
              width: aktif ? 1.5 : 1),
        ),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (ikon != null) ...[
                Icon(ikon,
                    size: 16,
                    color: aktif ? AppColors.biru : AppColors.teksGelap),
                const SizedBox(width: 6),
              ],
              Text(
                teks,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: aktif ? FontWeight.w700 : FontWeight.w500,
                  color: aktif ? AppColors.biru : AppColors.teksGelap,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Chip filter dengan gerah putih dan tombol filter (dipakai di katalog).
class PilGaris extends StatelessWidget {
  final String teks;
  final IconData? ikon;
  final VoidCallback? onTap;
  final bool aktif;
  const PilGaris({
    super.key,
    required this.teks,
    this.ikon,
    this.onTap,
    this.aktif = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: aktif ? AppColors.biruLembut : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: aktif ? AppColors.biru : AppColors.abuBatas),
        ),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (ikon != null) ...[
                Icon(ikon,
                    size: 15,
                    color: aktif ? AppColors.biru : AppColors.teksGelap),
                const SizedBox(width: 6),
              ],
              Text(teks,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color:
                          aktif ? AppColors.biru : AppColors.teksGelap)),
            ],
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------------------- Badge
/// Pil status hijau "● Tersedia".
class BadgeTersedia extends StatelessWidget {
  final String teks;
  final bool tersedia;
  const BadgeTersedia({super.key, this.teks = 'Tersedia', this.tersedia = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: tersedia ? AppColors.hijauMuda : AppColors.abuIsi,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: tersedia ? AppColors.hijau : AppColors.teksAbu,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            teks,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: tersedia ? AppColors.hijauTua : AppColors.teksAbu,
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------------------- Tombol
/// Tombol utama biru (bisa dinonaktifkan menjadi biru pudar).
class TombolPil extends StatelessWidget {
  final String teks;
  final VoidCallback? onTap;
  final bool memuat;
  final double tinggi;
  final double radius;
  final Color warna;
  final Widget? ikon;

  const TombolPil({
    super.key,
    required this.teks,
    this.onTap,
    this.memuat = false,
    this.tinggi = 56,
    this.radius = 999,
    this.warna = AppColors.biru,
    this.ikon,
  });

  @override
  Widget build(BuildContext context) {
    final aktif = onTap != null && !memuat;
    return SizedBox(
      height: tinggi,
      child: ElevatedButton(
        onPressed: aktif ? onTap : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: aktif ? warna : AppColors.nonaktif,
          disabledBackgroundColor: AppColors.nonaktif,
          foregroundColor: Colors.white,
          disabledForegroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(double.infinity, 0),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radius)),
          textStyle:
              const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        child: memuat
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white))
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(teks,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        softWrap: false,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700)),
                  ),
                  if (ikon != null) ...[
                    const SizedBox(width: 8),
                    ikon!,
                  ],
                ],
              ),
      ),
    );
  }
}

/// Tombol sekunder bergaris.
class TombolGaris extends StatelessWidget {
  final String teks;
  final VoidCallback? onTap;
  final double tinggi;
  final double radius;
  final Color warnaTeks;
  final Widget? ikon;

  const TombolGaris({
    super.key,
    required this.teks,
    this.onTap,
    this.tinggi = 56,
    this.radius = 999,
    this.warnaTeks = AppColors.teksGelap,
    this.ikon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: tinggi,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: warnaTeks,
          side: const BorderSide(color: AppColors.abuBatas),
          minimumSize: const Size(double.infinity, 0),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radius)),
          textStyle:
              const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (ikon != null) ...[ikon!, const SizedBox(width: 8)],
            Flexible(
              child: Text(teks,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  softWrap: false,
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: warnaTeks)),
            ),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------------------- Stepper
/// Pengatur jumlah: [−] nilai [+].
class StepperJumlah extends StatelessWidget {
  final int nilai;
  final VoidCallback? onKurang;
  final VoidCallback? onTambah;
  final double tinggi;
  const StepperJumlah({
    super.key,
    required this.nilai,
    this.onKurang,
    this.onTambah,
    this.tinggi = 44,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: tinggi,
      decoration: BoxDecoration(
        color: AppColors.abuIsi,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _tombol(Icons.remove, onKurang),
          SizedBox(
            width: 34,
            child: Center(
              child: Text('$nilai',
                  style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.teksGelap)),
            ),
          ),
          _tombol(Icons.add, onTambah),
        ],
      ),
    );
  }

  Widget _tombol(IconData ikon, VoidCallback? onTap) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        width: 40,
        height: tinggi,
        child: Icon(ikon,
            size: 18,
            color: onTap == null ? AppColors.nonaktif : AppColors.teksGelap),
      ),
    );
  }
}

// --------------------------------------------------------------- Toast
/// Toast gelap di tengah layar (mis. "Dimasukkan ke Keranjang").
void tampilkanToast(BuildContext context, String pesan,
    {IconData ikon = Icons.check}) {
  final overlay = Overlay.of(context);
  final entry = OverlayEntry(
    builder: (_) => Positioned.fill(
      child: IgnorePointer(
        child: Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
              decoration: BoxDecoration(
                color: AppColors.toast,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: const BoxDecoration(
                        color: Colors.white, shape: BoxShape.circle),
                    child: Icon(ikon,
                        size: 24, color: AppColors.teksGelap),
                  ),
                  const SizedBox(height: 12),
                  Text(pesan,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white)),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  overlay.insert(entry);
  Future.delayed(const Duration(milliseconds: 1500), entry.remove);
}

// --------------------------------------------------------- Pemisah titik
/// Pemisah tipis putus-putus untuk ringkasan pembayaran.
class PemisahTitik extends StatelessWidget {
  final Color warna;
  const PemisahTitik({super.key, this.warna = AppColors.abuBatas});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        const dash = 5.0, gap = 4.0;
        final n = (c.maxWidth / (dash + gap)).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            n,
            (_) => Container(
                width: dash, height: 1, color: warna),
          ),
        );
      },
    );
  }
}

// --------------------------------------------------------- Bar bawah
/// Wadah bar bawah yang menempel (dengan garis atas dan safe area).
class BarBawah extends StatelessWidget {
  final Widget anak;
  final EdgeInsetsGeometry padding;
  const BarBawah({
    super.key,
    required this.anak,
    this.padding = const EdgeInsets.fromLTRB(20, 14, 20, 14),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.abuGaris)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(padding: padding, child: anak),
      ),
    );
  }
}

/// Indikator home bar iOS.
class HomeBar extends StatelessWidget {
  const HomeBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8, bottom: 6),
      width: 130,
      height: 5,
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}

/// Bagian teks judul + isi abu dengan jarak baris lega.
class BlokTeks extends StatelessWidget {
  final String judul;
  final String isi;
  const BlokTeks({super.key, required this.judul, required this.isi});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(judul,
            style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: AppColors.teksGelap)),
        const SizedBox(height: 10),
        Text(isi,
            style: const TextStyle(
                fontSize: 15, height: 1.62, color: AppColors.teksAbu)),
      ],
    );
  }
}
