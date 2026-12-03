import 'package:flutter/material.dart';
import '../main.dart';
import '../services/api_service.dart';
import '../widgets/common.dart';
import 'checkout_screen.dart';

// L-10 Keranjang Belanja (UC-03)
class KeranjangScreen extends StatefulWidget {
  const KeranjangScreen({super.key});

  @override
  State<KeranjangScreen> createState() => _KeranjangScreenState();
}

class _KeranjangScreenState extends State<KeranjangScreen> {
  List keranjang = [];
  double total = 0;
  Set<int> terpilih = {};
  bool _loading = true;
  bool _mengubah = false;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final sesi = await api.ambilSesi();
    if (sesi == null) {
      setState(() => _loading = false);
      return;
    }
    final res = await api.get(
        'keranjang.php?action=daftar&id_pelanggan=${keInt(sesi['id_pelanggan'])}');
    if (!mounted) return;
    if (res['sukses'] == true) {
      final daftar = keList(res['keranjang']);
      setState(() {
        keranjang = daftar;
        total = keDouble(res['total']);
        // Pertahankan pilihan lama bila item masih ada, selain itu pilih semua.
        final idAda = daftar.map<int>((k) => keInt(k['id_keranjang'])).toSet();
        final sisa = terpilih.intersection(idAda);
        terpilih = sisa.isEmpty ? idAda : sisa;
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('${res['pesan'] ?? 'Gagal memuat keranjang'}'),
            backgroundColor: AppColors.merah));
      }
    }
  }

  double get totalTerpilih {
    double t = 0;
    for (final k in keranjang) {
      if (terpilih.contains(keInt(k['id_keranjang']))) {
        t += keDouble(k['subtotal']);
      }
    }
    return t;
  }

  int get jumlahTerpilih => terpilih.length;

  Future<void> _ubahJumlah(int id, int jumlah) async {
    if (jumlah <= 0 || _mengubah) return;
    setState(() => _mengubah = true);
    await api.put('keranjang.php?action=ubah&id_keranjang=$id',
        {'jumlah': jumlah});
    if (!mounted) return;
    setState(() => _mengubah = false);
    await _muat();
  }

  Future<void> _hapus(int id) async {
    setState(() => terpilih.remove(id));
    await api.delete('keranjang.php?action=hapus&id_keranjang=$id');
    if (!mounted) return;
    await _muat();
  }

  Future<void> _lanjut() async {
    final sesi = await api.ambilSesi();
    if (!mounted || sesi == null) return;
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => CheckoutScreen(
        idKeranjang: terpilih.toList(),
        total: totalTerpilih,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBarPutih(
        judul: 'Keranjang',
        aksi: const [SizedBox(width: 12)],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : keranjang.isEmpty
              ? _kosong()
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 6, 22, 10),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${keranjang.length} produk dalam keranjang',
                          style: const TextStyle(
                              fontSize: 14.5, color: AppColors.teksAbu),
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 90),
                        itemCount: keranjang.length,
                        itemBuilder: (context, i) => _item(keranjang[i]),
                      ),
                    ),
                  ],
                ),
      bottomNavigationBar: keranjang.isEmpty ? null : _barTotal(),
    );
  }

  Widget _kosong() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: const BoxDecoration(
                  color: AppColors.biruMuda, shape: BoxShape.circle),
              child: const Icon(Icons.shopping_cart_outlined,
                  size: 38, color: AppColors.biru),
            ),
            const SizedBox(height: 18),
            const Text('Keranjang masih kosong',
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.teksGelap)),
            const SizedBox(height: 8),
            const Text('Tambahkan produk aluminium pilihan Anda.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppColors.teksAbu)),
            const SizedBox(height: 22),
            SizedBox(
              width: 200,
              child: TombolPil(
                teks: 'Lihat Katalog',
                tinggi: 50,
                onTap: () => Navigator.of(context).maybePop(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _item(dynamic k) {
    final idK = keInt(k['id_keranjang']);
    final jumlah = keInt(k['jumlah']);
    final dipilih = terpilih.contains(idK);
    final gambar = '${k['gambar'] ?? ''}';
    final url = gambar.isEmpty
        ? ''
        : '${ApiService.baseUrl}/uploads.php?file=produk/$gambar';

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
                color: Color(0x0A000000), blurRadius: 14, offset: Offset(0, 4)),
          ],
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Kotak centang bulat
                GestureDetector(
                  onTap: () => setState(() {
                    if (dipilih) {
                      terpilih.remove(idK);
                    } else {
                      terpilih.add(idK);
                    }
                  }),
                  child: Container(
                    margin: const EdgeInsets.only(top: 44),
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: dipilih ? AppColors.hijau : Colors.white,
                      border: Border.all(
                          color: dipilih
                              ? AppColors.hijau
                              : const Color(0xFFD5DBE3),
                          width: 1.8),
                    ),
                    child: dipilih
                        ? const Icon(Icons.check, size: 15, color: Colors.white)
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 104,
                    height: 104,
                    child:
                        GambarProduk(url: url, ikon: Icons.view_in_ar_outlined),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('${k['nama_kategori'] ?? 'Komoditi'}',
                              style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.biru)),
                          const Spacer(),
                          GestureDetector(
                            onTap: () => _hapus(idK),
                            child: const Icon(Icons.close,
                                size: 18, color: AppColors.teksAbu),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${k['nama_produk'] ?? ''}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 17,
                            height: 1.3,
                            fontWeight: FontWeight.w700,
                            color: AppColors.teksGelap),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${k['nama_subkategori'] ?? ''}',
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.teksAbu),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            formatRupiah(keDouble(k['harga'])),
                            style: const TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.teksGelap),
                          ),
                          const SizedBox(width: 4),
                          const Padding(
                            padding: EdgeInsets.only(bottom: 2),
                            child: Text('/ pcs',
                                style: TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.teksAbu)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const SizedBox(width: 36),
                StepperJumlah(
                  nilai: jumlah,
                  onKurang:
                      jumlah > 1 ? () => _ubahJumlah(idK, jumlah - 1) : null,
                  onTambah: () => _ubahJumlah(idK, jumlah + 1),
                ),
                const Spacer(),
                Text(
                  formatRupiah(keDouble(k['subtotal'])),
                  style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.teksGelap),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _barTotal() {
    final aktif = terpilih.isNotEmpty;
    return BarBawah(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 12),
      anak: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Total',
                    style:
                        TextStyle(fontSize: 13, color: AppColors.teksAbu)),
              ),
              Text(
                formatRupiah(totalTerpilih),
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.teksGelap),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TombolPil(
            teks: 'Lanjut Checkout',
            tinggi: 52,
            radius: 14,
            onTap: aktif ? _lanjut : null,
            ikon: const Icon(Icons.arrow_forward, size: 18, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
