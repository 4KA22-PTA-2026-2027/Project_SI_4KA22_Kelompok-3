import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../main.dart';
import '../services/api_service.dart';
import '../widgets/common.dart';
import 'status_pesanan_screen.dart';

// L-12 Menunggu Pembayaran (UC-09)
class MenungguPembayaranScreen extends StatefulWidget {
  final String noPesanan;
  final double total;
  final String batas;

  const MenungguPembayaranScreen(
      {super.key,
      required this.noPesanan,
      required this.total,
      required this.batas});

  @override
  State<MenungguPembayaranScreen> createState() =>
      _MenungguPembayaranScreenState();
}

class _MenungguPembayaranScreenState extends State<MenungguPembayaranScreen> {
  bool _mengunggah = false;
  final String _rekening = '1234567890';
  final String _bank = 'BCA';
  final String _atasNama = 'PT Elite Sigmatech Industri';
  Timer? _timer;
  Duration _sisa = Duration.zero;

  static const _bulan = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  @override
  void initState() {
    super.initState();
    final batas = DateTime.tryParse(widget.batas);
    if (batas != null) {
      _sisa = batas.difference(DateTime.now());
      if (_sisa.isNegative) _sisa = Duration.zero;
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() {
          _sisa = batas.difference(DateTime.now());
          if (_sisa.isNegative) _sisa = Duration.zero;
        });
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _hitungMundur {
    final h = _sisa.inHours, m = _sisa.inMinutes.remainder(60);
    final d = _sisa.inSeconds.remainder(60);
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${d.toString().padLeft(2, '0')}';
  }

  // "24 Oktober, 14:30 WIB"
  String get _batasTeks {
    final b = DateTime.tryParse(widget.batas);
    if (b == null) return '-';
    final jam = b.hour.toString().padLeft(2, '0');
    final menit = b.minute.toString().padLeft(2, '0');
    return '${b.day} ${_bulan[(b.month - 1).clamp(0, 11)]}, $jam:$menit WIB';
  }

  Future<void> _unggahBukti() async {
    final picker = ImagePicker();
    final picked =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (picked == null) return;
    final sesi = await api.ambilSesi();
    if (sesi == null || !mounted) return;

    setState(() => _mengunggah = true);
    final res = await api.upload('pembayaran.php?action=unggah', picked.path, {
      'no_pesanan': widget.noPesanan,
      'id_pelanggan': '${sesi['id_pelanggan']}',
    });
    if (!mounted) return;
    setState(() => _mengunggah = false);
    if (res['sukses'] == true) {
      tampilkanToast(context, 'Berhasil Diunggah');
      Future.delayed(const Duration(milliseconds: 900), () {
        if (mounted) _showBerhasilDialog();
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('${res['pesan'] ?? 'Gagal mengunggah bukti'}'),
          backgroundColor: AppColors.merah));
    }
  }

  void _showBerhasilDialog() {
    showDialog(
      context: context,
      builder: (dialog) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 26, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 62,
                height: 62,
                decoration: const BoxDecoration(
                    color: AppColors.hijauMuda, shape: BoxShape.circle),
                child: const Icon(Icons.check,
                    size: 32, color: AppColors.hijau),
              ),
              const SizedBox(height: 18),
              const Text('Bukti Terkirim',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.teksGelap)),
              const SizedBox(height: 10),
              Text(
                'Bukti pembayaran pesanan ${widget.noPesanan} sedang menunggu verifikasi admin.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: AppColors.teksAbu),
              ),
              const SizedBox(height: 22),
              TombolPil(
                teks: 'Lihat Status Pesanan',
                tinggi: 52,
                onTap: () {
                  Navigator.of(dialog).pop();
                  Navigator.of(context).pushReplacement(MaterialPageRoute(
                      builder: (_) =>
                          StatusPesananScreen(noPesanan: widget.noPesanan)));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _salinRekening() {
    Clipboard.setData(ClipboardData(text: _rekening));
    tampilkanToast(context, 'Berhasil Disalin');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.latar,
      appBar: const AppBarPutih(judul: ''),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 110),
            children: [
              _kartuStatus(),
              const SizedBox(height: 14),
              _kartuRincian(),
              const SizedBox(height: 14),
              _kartuRekening(),
            ],
          ),
          const FabWa(bawah: 18),
        ],
      ),
      bottomNavigationBar: BarBawah(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        anak: TombolPil(
          teks: 'Unggah Bukti Pembayaran',
          tinggi: 54,
          radius: 14,
          memuat: _mengunggah,
          onTap: _unggahBukti,
        ),
      ),
    );
  }

  // ------------------------------------------------------------- kartu navy
  Widget _kartuStatus() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 24),
      decoration: BoxDecoration(
        color: AppColors.navyKartu,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: const BoxDecoration(
              color: AppColors.navyTile,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.access_time,
                size: 30, color: Color(0xFFB9C6DA)),
          ),
          const SizedBox(height: 20),
          const Kicker('Status Pembayaran', ukuran: 11.5, spasi: 2.2),
          const SizedBox(height: 10),
          const Text('Menunggu Pembayaran',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 25,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                  color: Colors.white)),
          const SizedBox(height: 10),
          const Text('Selesaikan pembayaran sebelum waktu berakhir.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 14, height: 1.55, color: Color(0xFF9AA7BD))),
          const SizedBox(height: 22),
          _hitungMundurBaris(),
        ],
      ),
    );
  }

  Widget _hitungMundurBaris() {
    final h = _sisa.inHours.toString().padLeft(2, '0');
    final m = _sisa.inMinutes.remainder(60).toString().padLeft(2, '0');
    final d = _sisa.inSeconds.remainder(60).toString().padLeft(2, '0');
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _kotakWaktu(h, 'JAM'),
        _titikDua(),
        _kotakWaktu(m, 'MENIT'),
        _titikDua(),
        _kotakWaktu(d, 'DETIK'),
      ],
    );
  }

  Widget _kotakWaktu(String nilai, String label) {
    return Column(
      children: [
        Container(
          width: 74,
          height: 66,
          decoration: BoxDecoration(
            color: AppColors.navyTile,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Center(
            child: Text(nilai,
                style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: Colors.white)),
          ),
        ),
        const SizedBox(height: 8),
        Text(label,
            style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.6,
                color: Color(0xFF7A8AA3))),
      ],
    );
  }

  Widget _titikDua() {
    return const Padding(
      padding: EdgeInsets.only(left: 6, right: 6, bottom: 22),
      child: Text(':',
          style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: Color(0xFF7A8AA3))),
    );
  }

  // ------------------------------------------------------------ rincian
  Widget _kartuRincian() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.abuGaris),
      ),
      child: Column(
        children: [
          BarisInfo(
            label: 'Order ID',
            nilai: NilaiInfo(widget.noPesanan, ukuran: 14),
          ),
          BarisInfo(
            label: 'Total Pembayaran',
            nilai: NilaiInfo(formatRupiah(widget.total),
                warna: AppColors.biru, ukuran: 16),
          ),
          const BarisInfo(
            label: 'Metode',
            nilai: NilaiInfo('Bank Transfer', ukuran: 14),
          ),
          BarisInfo(
            label: 'Batas Waktu',
            nilai: NilaiInfo(_batasTeks, ukuran: 14),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------- rekening
  Widget _kartuRekening() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.abuGaris),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 54,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFF0B4A9C),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(_bank,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Colors.white)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Nomor Rekening',
                        style: TextStyle(
                            fontSize: 12.5, color: AppColors.teksAbu)),
                    const SizedBox(height: 3),
                    Text(_rekening,
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                            color: AppColors.teksGelap)),
                  ],
                ),
              ),
              SizedBox(
                width: 74,
                child: TombolGaris(
                  teks: 'Salin',
                  tinggi: 40,
                  radius: 10,
                  onTap: _salinRekening,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text('a.n. $_atasNama',
              style: const TextStyle(
                  fontSize: 12.5, color: AppColors.teksAbu)),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.abuGaris),
          const SizedBox(height: 16),
          const Text('Instruksi Pembayaran',
              style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.teksGelap)),
          const SizedBox(height: 12),
          _instruksi('Transfer sesuai total pembayaran hingga 3 digit terakhir.'),
          _instruksi('Simpan bukti pembayaran Anda.'),
          _instruksi('Unggah bukti untuk mempercepat verifikasi.'),
        ],
      ),
    );
  }

  Widget _instruksi(String teks) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 7),
            width: 5,
            height: 5,
            decoration: const BoxDecoration(
                color: AppColors.teksAbu, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(teks,
                style: const TextStyle(
                    fontSize: 14, height: 1.55, color: AppColors.teksAbu)),
          ),
        ],
      ),
    );
  }
}
