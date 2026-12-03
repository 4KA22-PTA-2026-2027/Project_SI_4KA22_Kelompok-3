import 'package:flutter/material.dart';
import '../main.dart';
import '../services/api_service.dart';
import '../widgets/common.dart';
import 'notifikasi_screen.dart';
import 'keranjang_screen.dart';
import 'katalog_screen.dart';
import 'kategori_screen.dart';
import 'produk_screen.dart';

// L-04 Home / Beranda (UC-01)
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List kategori = [];
  List populer = [];
  bool _loading = true;
  String? _error;
  String _nama = '';
  final _cari = TextEditingController();

  @override
  void initState() {
    super.initState();
    _muatNama();
    _muat();
  }

  Future<void> _muatNama() async {
    final sesi = await api.ambilSesi();
    if (!mounted) return;
    setState(() => _nama = '${sesi?['nama'] ?? ''}'.trim());
  }

  Future<void> _muat() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final resK = await api.get('kategori.php?action=daftar');
      final resP = await api.get('produk.php?action=populer&limit=6');
      if (!mounted) return;
      if (resK['sukses'] == true && resP['sukses'] == true) {
        setState(() {
          kategori = keList(resK['kategori']);
          populer = keList(resP['produk']);
          _loading = false;
        });
      } else {
        setState(() {
          _error = 'Gagal memuat data';
          _loading = false;
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Koneksi gagal. Periksa jaringan Anda.';
        _loading = false;
      });
    }
  }

  void _bukaKategori(dynamic k) {
    Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => KategoriScreen(kategori: k)));
  }

  void _bukaKatalog({String cari = ''}) {
    Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => KatalogScreen(kataAwal: cari)));
  }

  // Ikon kategori dipetakan dari nama agar tampil sesuai desain.
  IconData _ikonKategori(String nama) {
    final n = nama.toLowerCase();
    if (n.contains('komoditi')) return Icons.blur_circular;
    if (n.contains('karoseri')) return Icons.local_shipping_outlined;
    if (n.contains('arsitektur')) return Icons.layers_outlined;
    if (n.contains('aksesoris')) return Icons.grid_view;
    if (n.contains('plat')) return Icons.crop_landscape;
    if (n.contains('hard')) return Icons.business_center_outlined;
    return Icons.category_outlined;
  }

  String _deskKategori(String nama) {
    final n = nama.toLowerCase();
    if (n.contains('komoditi')) return 'Pipa, siku, holo & profil aluminium';
    if (n.contains('karoseri')) return 'Material untuk bodi kendaraan';
    if (n.contains('arsitektur')) return 'Fasad, plafon & partisi bangunan';
    if (n.contains('aksesoris')) return 'Pelengkap & komponen pendukung';
    if (n.contains('plat')) return 'Plat lembaran berbagai ukuran';
    if (n.contains('hard')) return 'Hard case industrial tahan lama';
    return 'Produk aluminium berkualitas industri';
  }

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.latar,
      body: RefreshIndicator(
        onRefresh: _muat,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(),
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _banner(),
              ),
              const SizedBox(height: 26),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: JudulBagian(
                  judul: 'Kategori Produk',
                  aksi: 'Lihat semua',
                  onAksi: () => _bukaKatalog(),
                ),
              ),
              const SizedBox(height: 14),
              _bagianKategori(),
              const SizedBox(height: 26),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: JudulBagian(
                  judul: 'Produk Populer',
                  aksi: 'Lihat semua',
                  onAksi: () => _bukaKatalog(),
                ),
              ),
              const SizedBox(height: 14),
              _bagianPopuler(),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }

  // Header navy dengan sapaan, headline, dan kolom cari yang menembus batas.
  Widget _header() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(20, 54, 20, 52),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF0B1526), Color(0xFF0A1220)],
            ),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HeaderBeranda(
                aksi: [
                  TombolIkonNavy(
                    ikon: Icons.notifications_none_rounded,
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => const NotifikasiScreen())),
                  ),
                  TombolIkonNavy(
                    ikon: Icons.shopping_cart_outlined,
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => const KeranjangScreen())),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              Text(
                _nama.isEmpty ? 'Halo, Selamat Datang' : 'Halo, $_nama',
                style: const TextStyle(
                    fontSize: 13.5, color: Color(0xFF8C9AB0)),
              ),
              const SizedBox(height: 6),
              const Text(
                'Temukan material\nyang tepat.',
                style: TextStyle(
                    fontSize: 26,
                    height: 1.25,
                    fontWeight: FontWeight.w700,
                    color: Colors.white),
              ),
            ],
          ),
        ),
        // Kolom cari melayang di batas navy dan latar.
        Positioned(
          left: 20,
          right: 20,
          bottom: 0,
          child: Transform.translate(
            offset: const Offset(0, 26),
            child: PillCari(
              controller: _cari,
              hint: 'Cari produk aluminium...',
              onSubmitted: (_) => _bukaKatalog(cari: _cari.text),
            ),
          ),
        ),
      ],
    );
  }

  Widget _banner() {
    return GestureDetector(
      onTap: () => _bukaKatalog(),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.navyKartu,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Kicker('INDUSTRIAL GRADE',
                warna: AppColors.biruPucat, ukuran: 11, spasi: 1.6),
            const SizedBox(height: 12),
            const Text(
              'Temukan Produk Aluminium Sesuai Kebutuhan Anda',
              style: TextStyle(
                  fontSize: 19,
                  height: 1.35,
                  fontWeight: FontWeight.w700,
                  color: Colors.white),
            ),
            const SizedBox(height: 10),
            const Text(
              'Jelajahi produk berdasarkan kategori, spesifikasi, dan aplikasi.',
              style: TextStyle(
                  fontSize: 13.5, height: 1.5, color: Color(0xFF9AA7BD)),
            ),
            const SizedBox(height: 18),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Lihat Katalog',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.teksGelap)),
                  SizedBox(width: 6),
                  Icon(Icons.arrow_forward,
                      size: 16, color: AppColors.teksGelap),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bagianKategori() {
    if (_loading) {
      return const SizedBox(
        height: 180,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return SizedBox(
        height: 180,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_error!,
                  style: const TextStyle(color: AppColors.teksAbu)),
              TextButton(onPressed: _muat, child: const Text('Coba Lagi')),
            ],
          ),
        ),
      );
    }
    if (kategori.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Text('Belum ada kategori',
            style: TextStyle(color: AppColors.teksAbu)),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.92,
        ),
        itemCount: kategori.length,
        itemBuilder: (context, i) {
          final k = kategori[i];
          final nama = '${k['nama_kategori'] ?? ''}';
          return GestureDetector(
            onTap: () => _bukaKategori(k),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.abuGaris),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TileIkon(ikon: _ikonKategori(nama), ukuran: 44),
                  const SizedBox(height: 12),
                  Text(
                    nama,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.teksGelap),
                  ),
                  const SizedBox(height: 5),
                  Expanded(
                    child: Text(
                      _deskKategori(nama),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.4,
                          color: AppColors.teksAbu),
                    ),
                  ),
                  const Icon(Icons.arrow_forward,
                      size: 15, color: AppColors.biru),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _bagianPopuler() {
    if (_loading) {
      return const SizedBox(
        height: 120,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (populer.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Text('Belum ada produk',
            style: TextStyle(color: AppColors.teksAbu)),
      );
    }
    return Column(
      children: populer.map((p) {
        final gambar = '${p['gambar'] ?? ''}';
        final url = gambar.isEmpty
            ? ''
            : '${ApiService.baseUrl}/uploads.php?file=produk/$gambar';
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
          child: GestureDetector(
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) =>
                    ProdukScreen(idProduk: keInt(p['id_produk'])))),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.abuGaris),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(15)),
                    child: AspectRatio(
                      aspectRatio: 2.1,
                      child: GambarProduk(
                          url: url, ikon: Icons.view_in_ar_outlined),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${p['nama_kategori'] ?? ''}'.toUpperCase(),
                          style: gayaKicker(10.5,
                              warna: AppColors.biru, spasi: 1.1),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${p['nama_produk'] ?? ''}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 14.5,
                              height: 1.3,
                              fontWeight: FontWeight.w700,
                              color: AppColors.teksGelap),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${p['nama_subkategori'] ?? ''}',
                          style: const TextStyle(
                              fontSize: 12.5, color: AppColors.teksAbu),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            BadgeTersedia(
                                tersedia: keBool(p['status_tersedia'])),
                            const Spacer(),
                            Text(
                              formatRupiah(p['harga']),
                              style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.teksGelap),
                            ),
                            const SizedBox(width: 10),
                            const Text('Detail',
                                style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.biru)),
                            const Icon(Icons.arrow_forward,
                                size: 14, color: AppColors.biru),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
