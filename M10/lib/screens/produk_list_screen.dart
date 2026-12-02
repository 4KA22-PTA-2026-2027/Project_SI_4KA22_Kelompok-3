import 'package:flutter/material.dart';
import '../main.dart';
import '../services/api_service.dart';
import '../widgets/common.dart';
import 'produk_screen.dart';
import 'keranjang_screen.dart';

// L-08 Daftar Produk dalam satu subkategori (UC-01, UC-04)
class ProdukListScreen extends StatefulWidget {
  final int idSubkategori;
  final String judul;
  final String breadcrumb;

  const ProdukListScreen({
    super.key,
    required this.idSubkategori,
    required this.judul,
    required this.breadcrumb,
  });

  @override
  State<ProdukListScreen> createState() => _ProdukListScreenState();
}

class _ProdukListScreenState extends State<ProdukListScreen> {
  List produk = [];
  List _tampil = [];
  bool _loading = true;
  final _cari = TextEditingController();
  String _urut = '';

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final res = await api.get(
        'produk.php?action=daftar&id_subkategori=${widget.idSubkategori}');
    if (!mounted) return;
    if (res['sukses'] == true) {
      setState(() {
        produk = keList(res['produk']);
        _loading = false;
        _terapkan();
      });
    } else {
      setState(() => _loading = false);
    }
  }

  void _terapkan() {
    final q = _cari.text.trim().toLowerCase();
    var hasil = produk.where((p) {
      if (q.isEmpty) return true;
      final nama = '${p['nama_produk'] ?? ''}'.toLowerCase();
      final desk = '${p['deskripsi'] ?? ''}'.toLowerCase();
      return nama.contains(q) || desk.contains(q);
    }).toList();

    if (_urut == 'harga_asc') {
      hasil.sort((a, b) =>
          keDouble(a['harga']).compareTo(keDouble(b['harga'])));
    } else if (_urut == 'harga_desc') {
      hasil.sort((a, b) =>
          keDouble(b['harga']).compareTo(keDouble(a['harga'])));
    } else if (_urut == 'nama') {
      hasil.sort((a, b) => '${a['nama_produk']}'
          .toLowerCase()
          .compareTo('${b['nama_produk']}'.toLowerCase()));
    }
    _tampil = hasil;
  }

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bagian = widget.breadcrumb.split('›');
    final induk = bagian.length > 1 ? bagian[1].trim() : '';

    return Scaffold(
      backgroundColor: AppColors.latar,
      appBar: AppBarPutih(
        judul: widget.judul,
        aksi: [
          AksiKeranjang(
            jumlah: 0,
            onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const KeranjangScreen())),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              children: [
                Row(
                  children: [
                    const Text('Katalog',
                        style: TextStyle(
                            fontSize: 13, color: AppColors.teksAbu)),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6),
                      child: Icon(Icons.chevron_right,
                          size: 15, color: AppColors.teksAbu),
                    ),
                    Text(induk,
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.teksAbu)),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6),
                      child: Icon(Icons.chevron_right,
                          size: 15, color: AppColors.teksAbu),
                    ),
                    Text(widget.judul,
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.teksGelap)),
                  ],
                ),
                const SizedBox(height: 14),
                Text(widget.judul,
                    style: const TextStyle(
                        fontSize: 25,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                        color: AppColors.teksGelap)),
                const SizedBox(height: 8),
                Text(
                  'Berbagai pilihan ${widget.judul.toLowerCase()} aluminium untuk kebutuhan konstruksi, manufaktur, dan industri.',
                  style: const TextStyle(
                      fontSize: 14, height: 1.55, color: AppColors.teksAbu),
                ),
                const SizedBox(height: 18),
                PillCari(
                  controller: _cari,
                  hint: 'Cari ${widget.judul.toLowerCase()}',
                  batas: AppColors.abuBatas,
                  onSubmitted: (_) => setState(_terapkan),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _loading ? 'Memuat produk...' : '${_tampil.length} produk',
                        style: const TextStyle(
                            fontSize: 13.5, color: AppColors.teksAbu),
                      ),
                    ),
                    PilGaris(
                      teks: _urut.isEmpty
                          ? 'Urtkan'
                          : (_urut == 'harga_asc'
                              ? 'Termurah'
                              : _urut == 'harga_desc'
                                  ? 'Termahal'
                                  : 'A-Z'),
                      ikon: Icons.swap_vert,
                      aktif: _urut.isNotEmpty,
                      onTap: _pilihUrut,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (_loading)
                  const Padding(
                    padding: EdgeInsets.only(top: 60),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_tampil.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 60),
                    child: Center(
                      child: Text('Belum ada produk',
                          style: TextStyle(color: AppColors.teksAbu)),
                    ),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.62,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                    ),
                    itemCount: _tampil.length,
                    itemBuilder: (context, i) {
                      final p = _tampil[i];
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
                            builder: (_) =>
                                ProdukScreen(idProduk: keInt(p['id_produk'])),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pilihUrut() async {
    final hasil = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _SheetUrutList(nilaiAwal: _urut),
    );
    if (hasil == null) return;
    setState(() {
      _urut = hasil;
      _terapkan();
    });
  }
}

class _SheetUrutList extends StatelessWidget {
  final String nilaiAwal;
  const _SheetUrutList({this.nilaiAwal = ''});

  static const _opsi = [
    ('', 'Default'),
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
                            color: aktif ? AppColors.biru : AppColors.abuBatas,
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
