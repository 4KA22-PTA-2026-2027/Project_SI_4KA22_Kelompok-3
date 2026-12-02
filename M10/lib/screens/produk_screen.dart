import 'package:flutter/material.dart';
import '../main.dart';
import '../services/api_service.dart';
import '../widgets/common.dart';
import 'keranjang_screen.dart';

// L-09 Detail Produk (UC-02, UC-03)
class ProdukScreen extends StatefulWidget {
  final int idProduk;
  const ProdukScreen({super.key, required this.idProduk});

  @override
  State<ProdukScreen> createState() => _ProdukScreenState();
}

class _ProdukScreenState extends State<ProdukScreen> {
  Map<String, dynamic>? produk;
  bool _loading = true;
  int _jumlah = 10; // minimum pemesanan 10 pcs (SRS 7.1)
  int? _varianDipilih;
  bool _mengirim = false;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final res = await api.get(
        'produk.php?action=detail&id_produk=${widget.idProduk}');
    if (!mounted) return;
    if (res['sukses'] == true) {
      setState(() {
        produk = res['produk'] is Map<String, dynamic>
            ? res['produk'] as Map<String, dynamic>
            : null;
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
      _pesan('${res['pesan'] ?? 'Gagal memuat produk'}');
    }
  }

  void _pesan(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _tambahKeranjang({bool langsungCheckout = false}) async {
    if (_mengirim) return;
    final sesi = await api.ambilSesi();
    if (!mounted) return;
    if (sesi == null) {
      _pesan('Silakan masuk terlebih dahulu');
      return;
    }

    setState(() => _mengirim = true);
    final res = await api.post('keranjang.php?action=tambah', {
      'id_pelanggan': keInt(sesi['id_pelanggan']),
      'id_produk': widget.idProduk,
      'id_varian': _varianDipilih,
      'jumlah': _jumlah,
    });
    if (!mounted) return;
    setState(() => _mengirim = false);
    if (res['sukses'] == true) {
      if (langsungCheckout) {
        Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const KeranjangScreen()));
      } else {
        tampilkanToast(context, 'Dimasukkan ke Keranjang');
      }
    } else {
      _pesan('${res['pesan'] ?? 'Gagal menambahkan ke keranjang'}');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (produk == null) {
      return Scaffold(
        appBar: const AppBarPutih(judul: 'Detail Produk'),
        body: const Center(
          child: Text('Produk tidak ditemukan',
              style: TextStyle(color: AppColors.teksAbu)),
        ),
      );
    }

    final p = produk!;
    final tersedia = keBool(p['status_tersedia']);
    final gambar = '${p['gambar'] ?? ''}';
    final url = gambar.isEmpty
        ? ''
        : '${ApiService.baseUrl}/uploads.php?file=produk/$gambar';
    final harga = keDouble(p['harga']);
    final varian = keList(p['varian']);

    return Scaffold(
      backgroundColor: Colors.white,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _hero(url),
          Transform.translate(
            offset: const Offset(0, -28),
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: const EdgeInsets.fromLTRB(22, 26, 22, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Breadcrumb + status
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${p['nama_kategori'] ?? ''} › ${p['nama_subkategori'] ?? ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 14.5, color: AppColors.teksAbu),
                        ),
                      ),
                      const SizedBox(width: 12),
                      BadgeTersedia(
                        tersedia: tersedia,
                        teks: tersedia ? 'Tersedia' : 'Stok Habis',
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${p['nama_produk'] ?? ''}',
                    style: const TextStyle(
                        fontSize: 27,
                        height: 1.25,
                        fontWeight: FontWeight.w800,
                        color: AppColors.teksGelap),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'SKU: AL-PRD-${keInt(p['id_produk'])} · ${formatRupiah(harga)}',
                    style: const TextStyle(
                        fontSize: 14.5, color: AppColors.teksAbu),
                  ),
                  const SizedBox(height: 20),
                  const Divider(color: AppColors.abuGaris),
                  const SizedBox(height: 20),
                  BlokTeks(
                    judul: 'Deskripsi Produk',
                    isi: '${p['deskripsi'] ?? '-'}',
                  ),
                  const SizedBox(height: 24),
                  BlokTeks(
                    judul: 'Produk Ini Cocok Untuk',
                    isi: '${p['spesifikasi'] ?? '-'}',
                  ),
                  if (varian.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    const Text('Pilih Varian',
                        style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: AppColors.teksGelap)),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: varian.map<Widget>((v) {
                        final vid = keInt(v['id_varian']);
                        final label =
                            '${v['ukuran'] ?? ''} ${v['warna_finishing'] ?? ''}'
                                .trim();
                        if (label.isEmpty) return const SizedBox.shrink();
                        return ChipPil(
                          teks: label,
                          aktif: _varianDipilih == vid,
                          ikon: _varianDipilih == vid ? Icons.check : null,
                          onTap: () =>
                              setState(() => _varianDipilih = vid),
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: 24),
                  // Callout spesifikasi
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.abuKartu,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        _barisSpesifikasi(
                          'Ukuran & Tipe',
                          '${p['nama_subkategori'] ?? '-'} · ${p['nama_kategori'] ?? '-'}',
                        ),
                        const SizedBox(height: 12),
                        _barisSpesifikasi(
                          'Harga Satuan',
                          formatRupiah(harga),
                        ),
                        const SizedBox(height: 12),
                        _barisSpesifikasi(
                          'Ketersediaan',
                          tersedia ? 'Siap dikirim dari gudang' : 'Sedang kosong',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Divider(color: AppColors.abuGaris),
                  const SizedBox(height: 20),
                  // Jumlah pesanan
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Jumlah Pesanan',
                                style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.teksGelap)),
                            const SizedBox(height: 4),
                            Text(
                              'Minimum pemesanan 10 pcs · Total ${formatRupiah(harga * _jumlah)}',
                              style: const TextStyle(
                                  fontSize: 13.5, color: AppColors.teksAbu),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      StepperJumlah(
                        nilai: _jumlah,
                        tinggi: 48,
                        onKurang: _jumlah > 10
                            ? () => setState(() => _jumlah--)
                            : null,
                        onTambah: () => setState(() => _jumlah++),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BarBawah(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        anak: Row(
          children: [
            Expanded(
              child: TombolGaris(
                teks: 'Tambah ke Keranjang',
                tinggi: 54,
                onTap: tersedia && !_mengirim
                    ? () => _tambahKeranjang()
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TombolPil(
                teks: 'Pesan Sekarang',
                tinggi: 54,
                memuat: _mengirim,
                onTap: tersedia ? () => _tambahKeranjang(langsungCheckout: true) : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Foto hero penuh dengan tombol kembali bulat melayang.
  Widget _hero(String url) {
    return Stack(
      children: [
        AspectRatio(
          aspectRatio: 1.15,
          child: GambarProduk(url: url, ikon: Icons.view_in_ar_outlined),
        ),
        Positioned(
          top: 48,
          left: 18,
          child: GestureDetector(
            onTap: () => Navigator.of(context).maybePop(),
            child: Container(
              width: 46,
              height: 46,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                      color: Color(0x1F000000),
                      blurRadius: 14,
                      offset: Offset(0, 4)),
                ],
              ),
              child: const Icon(Icons.chevron_left,
                  size: 26, color: AppColors.teksGelap),
            ),
          ),
        ),
      ],
    );
  }

  Widget _barisSpesifikasi(String label, String nilai) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.check, size: 20, color: AppColors.biru),
        const SizedBox(width: 10),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(
                  fontSize: 14.5, height: 1.5, color: AppColors.teksAbu),
              children: [
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.teksGelap),
                ),
                TextSpan(text: nilai),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
