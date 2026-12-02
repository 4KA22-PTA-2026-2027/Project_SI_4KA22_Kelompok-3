import 'package:flutter/material.dart';
import '../main.dart';
import '../services/api_service.dart';
import '../widgets/common.dart';
import 'lacak_pesanan_screen.dart';

// L-14 Detail/Status Pesanan dengan linimasa (UC-09)
class StatusPesananScreen extends StatefulWidget {
  final String noPesanan;
  const StatusPesananScreen({super.key, required this.noPesanan});

  @override
  State<StatusPesananScreen> createState() => _StatusPesananScreenState();
}

class _StatusPesananScreenState extends State<StatusPesananScreen> {
  Map<String, dynamic>? pesanan;
  List items = [];
  bool _loading = true;

  // Delapan tahapan linimasa sesuai desain. Status basis data hanya
  // 'Menunggu Pembayaran' / 'Diproses' / 'Dikirim' / 'Selesai', jadi
  // kemajuan tahapan diturunkan dari status tersebut.
  static const _tahapan = [
    'Pesanan Dibuat',
    'Pembayaran Dikonfirmasi',
    'Pesanan Diproses',
    'Pesanan Dikemas',
    'Pesanan Dikirim',
    'Dalam Perjalanan',
    'Pesanan Sampai',
    'Selesai',
  ];

  static const _bulan = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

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
        'pesanan.php?action=detail&no_pesanan=${widget.noPesanan}&id_pelanggan=${sesi['id_pelanggan']}');
    if (!mounted) return;
    if (res['sukses'] == true) {
      setState(() {
        pesanan = res['pesanan'] is Map<String, dynamic> ? res['pesanan'] : null;
        items = keList(res['items']);
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
    }
  }

  // ------------------------------------------------------------ turunan data
  String get _status => '${pesanan?['status_pesanan'] ?? ''}';

  bool get _dibatalkan => _status == 'Dibatalkan';

  /// Indeks tahapan aktif. -1 berarti dibatalkan.
  int get _tahapSekarang {
    switch (_status) {
      case 'Menunggu Pembayaran':
        return 0;
      case 'Diproses':
        return 2;
      case 'Dikirim':
        return 5;
      case 'Selesai':
        return 7;
      default:
        return _dibatalkan ? -1 : 0;
    }
  }

  /// Label status untuk pil di kartu navy.
  String get _labelStatus {
    switch (_status) {
      case 'Diproses':
        return 'Diproses';
      case 'Dikirim':
        return 'Dalam Perjalanan';
      case 'Selesai':
        return 'Selesai';
      case 'Dibatalkan':
        return 'Dibatalkan';
      default:
        return 'Menunggu Pembayaran';
    }
  }

  Color get _warnaStatus {
    switch (_status) {
      case 'Dikirim':
      case 'Selesai':
        return AppColors.hijauTua;
      case 'Dibatalkan':
        return AppColors.merah;
      default:
        return AppColors.biru;
    }
  }

  String? get _tanggalPesan {
    final raw = '${pesanan?['tanggal_pesanan'] ?? ''}';
    final d = DateTime.tryParse(raw.replaceFirst(' ', 'T'));
    if (d == null) return null;
    final jam = d.hour.toString().padLeft(2, '0');
    final menit = d.minute.toString().padLeft(2, '0');
    return '${d.day} ${_bulan[(d.month - 1).clamp(0, 11)]} ${d.year}, $jam:$menit WIB';
  }

  /// Tanggal nyata per tahap yang tersedia di basis data. Tahapan tanpa
  /// sumber waktu diberi null dan ditampilkan sebagai "Menunggu".
  String? _waktuTahap(int idx) {
    if (_dibatalkan) return null;
    if (idx == 0) return _tanggalPesan;
    if (idx == 1) {
      // Pembayaran dikonfirmasi = waktu verifikasi pembayaran.
      final raw = '${pesanan?['waktu_verifikasi'] ?? ''}';
      if (raw.isEmpty) return null;
      final d = DateTime.tryParse(raw.replaceFirst(' ', 'T'));
      if (d == null) return null;
      final jam = d.hour.toString().padLeft(2, '0');
      final menit = d.minute.toString().padLeft(2, '0');
      return '${d.day} ${_bulan[(d.month - 1).clamp(0, 11)]} ${d.year} • $jam:$menit WIB';
    }
    return null;
  }

  String get _statusPembayaran =>
      '${pesanan?['status_pembayaran'] ?? 'Belum Ada Pembayaran'}';

  bool get _pembayaranTerkonfirmasi =>
      _statusPembayaran == 'Terkonfirmasi' || _status == 'Diproses' || _status == 'Dikirim' || _status == 'Selesai';

  // ------------------------------------------------------------------ build
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.latar,
      appBar: const AppBarPutih(judul: ''),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : pesanan == null
              ? _kosong()
              : Stack(
                  children: [
                    ListView(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 110),
                      children: [
                        _kartuNavy(),
                        const SizedBox(height: 14),
                        _dibatalkan ? _kartuDibatalkan() : _kartuLinimasa(),
                        const SizedBox(height: 14),
                        _kartuProduk(),
                        const SizedBox(height: 14),
                        _kartuAlamat(),
                        const SizedBox(height: 14),
                        _kartuPembayaran(),
                      ],
                    ),
                    const FabWa(bawah: 18),
                  ],
                ),
      bottomNavigationBar: pesanan == null
          ? null
          : BarBawah(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              anak: TombolPil(
                teks: 'Lacak Pesanan',
                tinggi: 54,
                radius: 14,
                ikon: const Icon(Icons.local_shipping_outlined,
                    size: 19, color: Colors.white),
                onTap: _bukaLacak,
              ),
            ),
    );
  }

  void _bukaLacak() {
    Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => LacakPesananScreen(
              noPesanan: widget.noPesanan,
              noResi: '${pesanan?['nomor_resi'] ?? ''}',
              status: _status,
              metode: '${pesanan?['metode_pengiriman'] ?? ''}',
              tanggalPesan: _tanggalPesan ?? '',
            )));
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
              child: const Icon(Icons.receipt_long_outlined,
                  size: 38, color: AppColors.biru),
            ),
            const SizedBox(height: 18),
            const Text('Pesanan tidak ditemukan',
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.teksGelap)),
            const SizedBox(height: 8),
            const Text(
                'Periksa kembali pesanan Anda atau muat ulang halaman.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppColors.teksAbu)),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------- kartu navy
  Widget _kartuNavy() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.navyKartu,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Kicker('Order ID', ukuran: 11.5, spasi: 2.2),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(widget.noPesanan,
                    style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: Colors.white)),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                          color: _warnaStatus, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 6),
                    Text(_labelStatus,
                        style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: _warnaStatus)),
                  ],
                ),
              ),
            ],
          ),
          if (_tanggalPesan != null) ...[
            const SizedBox(height: 8),
            Text('Dipesan $_tanggalPesan',
                style: const TextStyle(
                    fontSize: 13, color: Color(0xFF9AA7BD))),
          ],
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- linimasa
  Widget _kartuLinimasa() {
    return KartuPutih(
      padding: const EdgeInsets.all(20),
      anak: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Status Pesanan',
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.teksGelap)),
          const SizedBox(height: 18),
          ...List.generate(_tahapan.length, (i) => _barisTahap(i)),
        ],
      ),
    );
  }

  Widget _barisTahap(int i) {
    final aktif = i <= _tahapSekarang;
    final sekarang = i == _tahapSekarang;
    final waktu = _waktuTahap(i);
    final terakhir = i == _tahapan.length - 1;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Rel: lingkaran tahap + garis penghubung.
          SizedBox(
            width: 30,
            child: Column(
              children: [
                _bolaTahap(i, aktif, sekarang),
                if (!terakhir)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: aktif ? AppColors.hijau : AppColors.abuBatas,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: terakhir ? 0 : 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_tahapan[i],
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: aktif
                              ? AppColors.teksGelap
                              : AppColors.nonaktif)),
                  const SizedBox(height: 3),
                  Text(
                    waktu ?? (aktif ? 'Selesai' : 'Menunggu'),
                    style: TextStyle(
                        fontSize: 11.5,
                        color: aktif ? AppColors.teksAbu : AppColors.nonaktif),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bolaTahap(int i, bool aktif, bool sekarang) {
    if (aktif && !sekarang) {
      // Tahap yang sudah terlewati: hijau penuh dengan tanda centang.
      return Container(
        width: 24,
        height: 24,
        decoration:
            const BoxDecoration(color: AppColors.hijau, shape: BoxShape.circle),
        child: const Icon(Icons.check, size: 14, color: Colors.white),
      );
    }
    if (sekarang) {
      // Tahap saat ini: cincin biru dengan nomor tahap.
      return Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.biru, width: 2),
        ),
        child: Center(
          child: Text('${_tahapSekarang + 1}',
              style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.biru)),
        ),
      );
    }
    // Tahap yang belum tercapai: garis abu dengan nomor tahap.
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.abuBatas, width: 1.6),
      ),
      child: Center(
        child: Text('${i + 1}',
            style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.nonaktif)),
      ),
    );
  }

  Widget _kartuDibatalkan() {
    return KartuPutih(
      padding: const EdgeInsets.all(20),
      anak: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
                color: Color(0x14D92D20), shape: BoxShape.circle),
            child: const Icon(Icons.close, size: 22, color: AppColors.merah),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pesanan Dibatalkan',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.merah)),
                SizedBox(height: 4),
                Text(
                    'Pesanan ini dibatalkan sebelum pembayaran dikonfirmasi.',
                    style:
                        TextStyle(fontSize: 13, color: AppColors.teksAbu)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------ produk
  Widget _kartuProduk() {
    return KartuPutih(
      padding: const EdgeInsets.all(18),
      anak: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const TileIkon(ikon: Icons.inventory_2_outlined),
              const SizedBox(width: 12),
              const Expanded(
                child: Text('Produk',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.teksGelap)),
              ),
              Text('${items.length} item',
                  style:
                      const TextStyle(fontSize: 13, color: AppColors.teksAbu)),
            ],
          ),
          const SizedBox(height: 8),
          ...items.map<Widget>((it) => _barisProduk(it)).toList(),
          const SizedBox(height: 6),
          const Divider(height: 1, color: AppColors.abuGaris),
          const SizedBox(height: 14),
          Row(
            children: [
              const Expanded(
                child: Text('Total Pesanan',
                    style: TextStyle(
                        fontSize: 14, color: AppColors.teksAbu)),
              ),
              Text(formatRupiah(keDouble(pesanan?['total_pesanan'])),
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.teksGelap)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _barisProduk(dynamic it) {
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
      padding: const EdgeInsets.only(top: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 56,
              height: 56,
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
                        fontSize: 15,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                        color: AppColors.teksGelap)),
                if (detail.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(detail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 13, color: AppColors.teksAbu)),
                ],
                const SizedBox(height: 2),
                Text('$jumlah pcs • ${formatRupiah(harga)}',
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.teksAbu)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(formatRupiah(keDouble(it['subtotal'])),
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.teksGelap)),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------ alamat
  Widget _kartuAlamat() {
    return KartuPutih(
      padding: const EdgeInsets.all(18),
      anak: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const TileIkon(ikon: Icons.location_on_outlined),
              const SizedBox(width: 12),
              const Expanded(
                child: Text('Alamat Pengiriman',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.teksGelap)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text('${pesanan?['nama_penerima'] ?? '-'}',
              style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.teksGelap)),
          const SizedBox(height: 6),
          Text('${pesanan?['alamat_pengiriman'] ?? '-'}',
              style: const TextStyle(
                  fontSize: 14, height: 1.6, color: AppColors.teksAbu)),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.phone_outlined,
                  size: 15, color: AppColors.teksAbu),
              const SizedBox(width: 6),
              Text('${pesanan?['kontak_pelanggan'] ?? '-'}',
                  style:
                      const TextStyle(fontSize: 14, color: AppColors.teksAbu)),
            ],
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------- pembayaran
  Widget _kartuPembayaran() {
    final terkonfirmasi = _pembayaranTerkonfirmasi;
    return KartuPutih(
      padding: const EdgeInsets.all(18),
      anak: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const TileIkon(ikon: Icons.credit_card),
              const SizedBox(width: 12),
              const Expanded(
                child: Text('Pembayaran',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.teksGelap)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          BarisInfo(
            label: 'Metode',
            nilai: const NilaiInfo('Bank Transfer', ukuran: 14),
          ),
          BarisInfo(
            label: 'Bank',
            nilai: const NilaiInfo('BCA', ukuran: 14),
          ),
          BarisInfo(
            label: 'Status',
            nilai: _pilPembayaran(terkonfirmasi),
          ),
          if ('${pesanan?['keterangan'] ?? ''}'.isNotEmpty)
            BarisInfo(
              label: 'Keterangan',
              nilai: NilaiInfo('${pesanan?['keterangan']}', ukuran: 14),
            ),
        ],
      ),
    );
  }

  Widget _pilPembayaran(bool terkonfirmasi) {
    final warna = terkonfirmasi ? AppColors.hijauTua : AppColors.biru;
    final latar = terkonfirmasi ? AppColors.hijauMuda : AppColors.biruMuda;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration:
                BoxDecoration(color: warna, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(terkonfirmasi ? 'Dibayar' : _statusPembayaran,
              style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: warna)),
        ],
      ),
    );
  }
}
