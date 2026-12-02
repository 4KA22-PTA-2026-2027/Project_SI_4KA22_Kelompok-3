import 'package:flutter/material.dart';
import '../main.dart';
import '../services/api_service.dart';
import '../widgets/common.dart';
import 'produk_screen.dart';
import 'keranjang_screen.dart';

// L-05 Katalog Produk dengan cari, filter, urutkan (UC-01, UC-04)
class KatalogScreen extends StatefulWidget {
  final String kataAwal;

  /// True bila dipakai sebagai tab di MainShell (tanpa tombol kembali).
  final bool diTab;
  const KatalogScreen({super.key, this.kataAwal = '', this.diTab = false});

  @override
  State<KatalogScreen> createState() => _KatalogScreenState();
}

class _KatalogScreenState extends State<KatalogScreen> {
  List produk = [];
  List kategori = [];
  bool _loading = true;
  final _cari = TextEditingController();

  // Filter aktif
  String? _kategoriDipilih;
  double? _minHarga;
  double? _maxHarga;
  String _urut = '';

  @override
  void initState() {
    super.initState();
    _cari.text = widget.kataAwal;
    _muatKategori();
    _muatProduk();
  }

  Future<void> _muatKategori() async {
    final res = await api.get('kategori.php?action=daftar');
    if (res['sukses'] == true && mounted) {
      setState(() => kategori = keList(res['kategori']));
    }
  }

  Future<void> _muatProduk() async {
    setState(() => _loading = true);
    final q = {
      if (_cari.text.isNotEmpty) 'q': _cari.text,
      if (_kategoriDipilih != null) 'id_kategori': '$_kategoriDipilih',
      if (_minHarga != null) 'min_harga': '${_minHarga!.round()}',
      if (_maxHarga != null) 'max_harga': '${_maxHarga!.round()}',
      if (_urut.isNotEmpty) 'urut': _urut,
    };
    final res = await api.get('produk.php?action=daftar', q);
    if (!mounted) return;
    if (res['sukses'] == true) {
      setState(() {
        produk = keList(res['produk']);
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
    }
  }

  Future<void> _bukaFilter() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SheetFilterProduk(
        kategori: kategori,
        kategoriAwal: _kategoriDipilih,
        minAwal: _minHarga,
        maxAwal: _maxHarga,
        onTerapkan: (kat, min, max) {
          setState(() {
            _kategoriDipilih = kat;
            _minHarga = min;
            _maxHarga = max;
          });
          _muatProduk();
        },
        onReset: () {
          setState(() {
            _kategoriDipilih = null;
            _minHarga = null;
            _maxHarga = null;
          });
          _muatProduk();
        },
      ),
    );
  }

  Future<void> _bukaUrut() async {
    final hasil = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _SheetUrut(nilaiAwal: _urut),
    );
    if (hasil == null) return;
    setState(() => _urut = hasil);
    _muatProduk();
  }

  void _bukaKeranjang() {
    Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const KeranjangScreen()));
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
      appBar: AppBarPutih(
        judul: 'Katalog',
        tampilkanKembali: !widget.diTab,
        aksi: [
          AksiKeranjang(jumlah: 0, onTap: _bukaKeranjang),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
            child: PillCari(
              controller: _cari,
              hint: 'Cari nama atau tipe produk',
              batas: AppColors.abuBatas,
              onSubmitted: (_) => _muatProduk(),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                ChipPil(
                  teks: 'Semua',
                  aktif: _kategoriDipilih == null,
                  onTap: () {
                    setState(() => _kategoriDipilih = null);
                    _muatProduk();
                  },
                ),
                const SizedBox(width: 8),
                ...kategori.map((k) {
                  final id = '${k['id_kategori']}';
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChipPil(
                      teks: '${k['nama_kategori'] ?? ''}',
                      aktif: _kategoriDipilih == id,
                      onTap: () {
                        setState(() => _kategoriDipilih =
                            _kategoriDipilih == id ? null : id);
                        _muatProduk();
                      },
                    ),
                  );
                }),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${produk.length} produk ditemukan',
                    style: const TextStyle(
                        fontSize: 13.5, color: AppColors.teksAbu),
                  ),
                ),
                PilGaris(
                  teks: 'Filter',
                  ikon: Icons.filter_list,
                  aktif: _kategoriDipilih != null ||
                      _minHarga != null ||
                      _maxHarga != null,
                  onTap: _bukaFilter,
                ),
                const SizedBox(width: 8),
                PilGaris(
                  teks: 'Urtkan',
                  ikon: Icons.swap_vert,
                  aktif: _urut.isNotEmpty,
                  onTap: _bukaUrut,
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : produk.isEmpty
                    ? const Center(
                        child: Text('Produk tidak ditemukan',
                            style: TextStyle(color: AppColors.teksAbu)))
                    : RefreshIndicator(
                        onRefresh: _muatProduk,
                        child: GridView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.62,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                          ),
                          itemCount: produk.length,
                          itemBuilder: (context, i) {
                            final p = produk[i];
                            final gambar = '${p['gambar'] ?? ''}';
                            final url = gambar.isEmpty
                                ? ''
                                : '${ApiService.baseUrl}/uploads.php?file=produk/$gambar';
                            return KartuProduk(
                              nama: '${p['nama_produk'] ?? ''}',
                              kode: 'AL-${keInt(p['id_produk'])}',
                              kategori: '${p['nama_kategori'] ?? ''}',
                              gambar: url,
                              tersedia: keBool(p['status_tersedia']),
                              onDetail: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ProdukScreen(
                                      idProduk: keInt(p['id_produk'])),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------ Sheet filter
/// Panel filter dari bawah sesuai desain: grup chip + tombol reset/terapkan.
class SheetFilterProduk extends StatefulWidget {
  final List kategori;
  final String? kategoriAwal;
  final double? minAwal;
  final double? maxAwal;
  final void Function(String?, double?, double?) onTerapkan;
  final VoidCallback? onReset;

  const SheetFilterProduk({
    super.key,
    required this.kategori,
    this.kategoriAwal,
    this.minAwal,
    this.maxAwal,
    required this.onTerapkan,
    this.onReset,
  });

  @override
  State<SheetFilterProduk> createState() => _SheetFilterProdukState();
}

class _SheetFilterProdukState extends State<SheetFilterProduk> {
  String? _kat;
  final _min = TextEditingController();
  final _max = TextEditingController();

  static const _pilihanHarga = [
    ('< 500 ribu', null, 500000.0),
    ('500 rb - 1 jt', 500000.0, 1000000.0),
    ('1 jt - 5 jt', 1000000.0, 5000000.0),
    ('> 5 jt', 5000000.0, null),
  ];
  int _hargaAktif = -1;

  @override
  void initState() {
    super.initState();
    _kat = widget.kategoriAwal;
    if (widget.minAwal != null) _min.text = widget.minAwal!.round().toString();
    if (widget.maxAwal != null) _max.text = widget.maxAwal!.round().toString();
  }

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final adaFilter =
        _kat != null || _min.text.isNotEmpty || _max.text.isNotEmpty;
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SheetPutih(
        judul: 'Filter Produk',
        anak: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Kicker('KATEGORI',
                warna: AppColors.teksAbu, ukuran: 11.5, spasi: 1.4),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.kategori.map((k) {
                final id = '${k['id_kategori']}';
                return ChipPil(
                  teks: '${k['nama_kategori'] ?? ''}',
                  aktif: _kat == id,
                  ikon: _kat == id ? Icons.check : null,
                  onTap: () =>
                      setState(() => _kat = _kat == id ? null : id),
                );
              }).toList(),
            ),
            const SizedBox(height: 22),
            const Kicker('RENTANG HARGA',
                warna: AppColors.teksAbu, ukuran: 11.5, spasi: 1.4),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children:
                  List.generate(_pilihanHarga.length, (i) {
                final aktif = _hargaAktif == i;
                return ChipPil(
                  teks: _pilihanHarga[i].$1,
                  aktif: aktif,
                  ikon: aktif ? Icons.check : null,
                  onTap: () => setState(() {
                    _hargaAktif = aktif ? -1 : i;
                    if (aktif) {
                      _min.clear();
                      _max.clear();
                    } else {
                      final p = _pilihanHarga[i];
                      _min.text = p.$2 == null ? '' : '${p.$2!.round()}';
                      _max.text = p.$3 == null ? '' : '${p.$3!.round()}';
                    }
                  }),
                );
              }),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _min,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() => _hargaAktif = -1),
                    style: const TextStyle(fontSize: 14),
                    decoration: const InputDecoration(
                        hintText: 'Harga minimum',
                        prefixText: 'Rp ',
                        isDense: true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _max,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() => _hargaAktif = -1),
                    style: const TextStyle(fontSize: 14),
                    decoration: const InputDecoration(
                        hintText: 'Harga maksimum',
                        prefixText: 'Rp ',
                        isDense: true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 56,
                    child: Material(
                      color: AppColors.abuIsi,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          setState(() {
                            _kat = null;
                            _min.clear();
                            _max.clear();
                            _hargaAktif = -1;
                          });
                          widget.onReset?.call();
                          Navigator.of(context).pop();
                        },
                        child: const Center(
                          child: Text('Reset',
                              style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.teksGelap)),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: TombolPil(
                    teks: 'Tampilkan Produk',
                    radius: 14,
                    onTap: adaFilter
                        ? () {
                            widget.onTerapkan(
                              _kat,
                              _min.text.isNotEmpty
                                  ? double.tryParse(_min.text)
                                  : null,
                              _max.text.isNotEmpty
                                  ? double.tryParse(_max.text)
                                  : null,
                            );
                            Navigator.of(context).pop();
                          }
                        : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// -------------------------------------------------------------- Sheet urut
class _SheetUrut extends StatelessWidget {
  final String nilaiAwal;
  const _SheetUrut({this.nilaiAwal = ''});

  static const _opsi = [
    ('', 'Terbaru'),
    ('harga_asc', 'Harga terendah'),
    ('harga_desc', 'Harga tertinggi'),
    ('nama', 'Nama A-Z'),
  ];

  @override
  Widget build(BuildContext context) {
    return SheetPutih(
      judul: 'Urutkan Produk',
      anak: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ..._opsi.map((o) {
            final aktif = o.$1 == nilaiAwal;
            return GestureDetector(
              onTap: () => Navigator.of(context).pop(o.$1),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 15),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(o.$2,
                          style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: aktif
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: AppColors.teksGelap)),
                    ),
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: aktif ? AppColors.biru : Colors.transparent,
                        border: Border.all(
                            color: aktif
                                ? AppColors.biru
                                : AppColors.abuBatas,
                            width: 1.5),
                      ),
                      child: aktif
                          ? const Icon(Icons.check,
                              size: 14, color: Colors.white)
                          : null,
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
