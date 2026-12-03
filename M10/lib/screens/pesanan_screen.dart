import 'package:flutter/material.dart';
import '../main.dart';
import '../services/api_service.dart';
import '../widgets/common.dart';
import 'menunggu_pembayaran_screen.dart';
import 'status_pesanan_screen.dart';

// L-13 Riwayat Pesanan (UC-05)
class PesananScreen extends StatefulWidget {
  final bool diTab;

  const PesananScreen({super.key, this.diTab = false});

  @override
  State<PesananScreen> createState() => _PesananScreenState();
}

class _PesananScreenState extends State<PesananScreen> {
  static const _tabs = ['Semua', 'Diproses', 'Dikirim', 'Selesai'];
  static const _bulan = [
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MEI',
    'JUN',
    'JUL',
    'AGU',
    'SEP',
    'OKT',
    'NOV',
    'DES',
  ];

  int _tab = 0;
  List pesanan = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final sesi = await api.ambilSesi();
    if (!mounted) return;
    if (sesi == null) {
      setState(() {
        pesanan = [];
        _loading = false;
      });
      return;
    }
    final status = _tabs[_tab];
    final res = await api.get(
        'pesanan.php?action=daftar&id_pelanggan=${keInt(sesi['id_pelanggan'])}&status=$status');
    if (!mounted) return;
    setState(() {
      if (res['sukses'] == true) {
        pesanan = keList(res['pesanan']);
      } else {
        pesanan = [];
      }
      _loading = false;
    });
  }

  void _pilihTab(int i) {
    if (i == _tab) return;
    setState(() {
      _tab = i;
      _loading = true;
    });
    _muat();
  }

  void _bukaDetail(dynamic p) {
    final status = '${p['status_pesanan'] ?? ''}';
    if (status == 'Menunggu Pembayaran') {
      Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => MenungguPembayaranScreen(
                noPesanan: '${p['no_pesanan'] ?? ''}',
                total: keDouble(p['total_pesanan']),
                batas: '${p['batas_pembayaran'] ?? ''}',
              )));
    } else {
      Navigator.of(context).push(MaterialPageRoute(
          builder: (_) =>
              StatusPesananScreen(noPesanan: '${p['no_pesanan'] ?? ''}')));
    }
  }

  // ------------------------------------------------------------ format
  String _tanggalTeks(String raw) {
    final d = DateTime.tryParse(raw.replaceFirst(' ', 'T'));
    if (d == null) return raw.toUpperCase();
    return '${d.day} ${_bulan[(d.month - 1).clamp(0, 11)]} ${d.year}';
  }

  String _labelStatus(String s) {
    switch (s) {
      case 'Menunggu Pembayaran':
        return 'Menunggu Pembayaran';
      case 'Diproses':
        return 'Diproses';
      case 'Dikirim':
        return 'Dalam Perjalanan';
      case 'Selesai':
        return 'Selesai';
      case 'Dibatalkan':
        return 'Dibatalkan';
      default:
        return s.isEmpty ? 'Menunggu Pembayaran' : s;
    }
  }

  Color _warnaStatus(String s) {
    switch (s) {
      case 'Dikirim':
      case 'Selesai':
        return AppColors.hijauTua;
      case 'Dibatalkan':
        return AppColors.merah;
      default:
        return AppColors.biru;
    }
  }

  Color _latarStatus(String s) {
    switch (s) {
      case 'Dikirim':
      case 'Selesai':
        return AppColors.hijauMuda;
      case 'Dibatalkan':
        return const Color(0x14D92D20);
      default:
        return AppColors.biruMuda;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.latar,
      appBar: AppBarPutih(
        judul: 'Pesanan',
        tampilkanKembali: !widget.diTab,
        aksi: const [SizedBox(width: 12)],
      ),
      body: Column(
        children: [
          _barTab(),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.biru,
              onRefresh: _muat,
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : pesanan.isEmpty
                      ? _kosong()
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
                          itemCount: pesanan.length,
                          itemBuilder: (context, i) => _kartuPesanan(pesanan[i]),
                        ),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------- tab strip
  Widget _barTab() {
    return Container(
      color: Colors.white,
      child: Container(
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.abuBatas)),
        ),
        child: Row(
          children: List.generate(_tabs.length, (i) {
            final aktif = i == _tab;
            return Expanded(
              child: GestureDetector(
                onTap: () => _pilihTab(i),
                behavior: HitTestBehavior.opaque,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      child: Text(
                        _tabs[i],
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight:
                              aktif ? FontWeight.w700 : FontWeight.w500,
                          color: aktif
                              ? AppColors.biru
                              : AppColors.teksAbu,
                        ),
                      ),
                    ),
                    Container(
                      height: 3,
                      color: aktif ? AppColors.biru : Colors.transparent,
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  // ------------------------------------------------------------ empty state
  Widget _kosong() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(32, 90, 32, 32),
      children: [
        Center(
          child: Column(
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: const BoxDecoration(
                    color: AppColors.biruMuda, shape: BoxShape.circle),
                child: const Icon(Icons.receipt_long_outlined,
                    size: 38, color: AppColors.biru),
              ),
              const SizedBox(height: 18),
              const Text('Belum ada pesanan',
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.teksGelap)),
              const SizedBox(height: 8),
              const Text('Pesanan yang Anda buat akan muncul di sini.',
                  textAlign: TextAlign.center,
                  style:
                      TextStyle(fontSize: 14, color: AppColors.teksAbu)),
            ],
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------ kartu order
  Widget _kartuPesanan(dynamic p) {
    final status = '${p['status_pesanan'] ?? ''}';
    final items = keList(p['items']);
    final total = keDouble(p['total_pesanan']);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GestureDetector(
        onTap: () => _bukaDetail(p),
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.abuGaris),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _tanggalTeks('${p['tanggal_pesanan'] ?? ''}'),
                      style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.6,
                          color: AppColors.teksAbu),
                    ),
                  ),
                  _pilStatus(status),
                ],
              ),
              const SizedBox(height: 10),
              Text('${p['no_pesanan'] ?? ''}',
                  style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: AppColors.teksGelap)),
              const SizedBox(height: 14),
              if (items.isEmpty)
                Text(
                  '${keInt(p['jumlah_item'])} item dalam pesanan ini',
                  style: const TextStyle(
                      fontSize: 14, color: AppColors.teksAbu),
                )
              else
                ...items.map<Widget>((it) => _barisItem(it)).toList(),
              const SizedBox(height: 14),
              const Divider(height: 1, color: AppColors.abuGaris),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Total Pesanan',
                            style: TextStyle(
                                fontSize: 12.5, color: AppColors.teksAbu)),
                        const SizedBox(height: 3),
                        Text(formatRupiah(total),
                            style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: AppColors.teksGelap)),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 120,
                    child: TombolGaris(
                      teks: 'Lihat Detail',
                      tinggi: 40,
                      radius: 10,
                      onTap: () => _bukaDetail(p),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pilStatus(String status) {
    final warna = _warnaStatus(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _latarStatus(status),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: warna, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(_labelStatus(status),
              style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: warna)),
        ],
      ),
    );
  }

  Widget _barisItem(dynamic it) {
    final gambar = '${it['gambar'] ?? ''}';
    final url = gambar.isEmpty
        ? ''
        : '${ApiService.baseUrl}/uploads.php?file=produk/$gambar';
    final varian = '${it['ukuran'] ?? ''}';
    final finishing = '${it['warna_finishing'] ?? ''}';
    final detail = [
      if (varian.isNotEmpty) varian,
      if (finishing.isNotEmpty) finishing,
    ].join(' • ');
    final jumlah = keInt(it['jumlah']);
    final harga = keDouble(it['harga_saat_pesan']);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 68,
              height: 68,
              child: GambarProduk(url: url, ikon: Icons.view_in_ar_outlined),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${it['nama_produk'] ?? ''}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 16,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                        color: AppColors.teksGelap)),
                if (detail.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(detail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 13.5, color: AppColors.teksAbu)),
                ],
                const SizedBox(height: 3),
                Text('$jumlah pcs • ${formatRupiah(harga)}',
                    style: const TextStyle(
                        fontSize: 13.5, color: AppColors.teksAbu)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
