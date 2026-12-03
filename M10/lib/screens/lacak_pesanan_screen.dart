import 'package:flutter/material.dart';
import '../main.dart';
import '../widgets/common.dart';

// L-15 Lacak Pesanan (UC-09). Peristiwa pengiriman diturunkan dari
// status pesanan dan nomor resi yang benar-benar ada; tidak ada data
// pelacakan pihak ketiga yang direkayasa.
class LacakPesananScreen extends StatefulWidget {
  final String noPesanan;
  final String noResi;
  final String status;
  final String metode;
  final String tanggalPesan;

  const LacakPesananScreen({
    super.key,
    required this.noPesanan,
    required this.noResi,
    required this.status,
    required this.metode,
    required this.tanggalPesan,
  });

  @override
  State<LacakPesananScreen> createState() => _LacakPesananScreenState();
}

class _LacakPesananScreenState extends State<LacakPesananScreen> {
  final _cari = TextEditingController();

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  bool get _dikirim =>
      widget.status == 'Dikirim' || widget.status == 'Selesai';

  String get _labelStatus {
    switch (widget.status) {
      case 'Diproses':
        return 'Diproses';
      case 'Dikirim':
        return 'Dalam Perjalanan';
      case 'Selesai':
        return 'Selesai';
      default:
        return 'Menunggu Pembayaran';
    }
  }

  String get _subStatus {
    switch (widget.status) {
      case 'Diproses':
        return 'Pesanan sedang diproses di gudang.';
      case 'Dikirim':
        return 'Pesanan sedang menuju lokasi Anda.';
      case 'Selesai':
        return 'Pesanan telah tiba di lokasi Anda.';
      default:
        return 'Menunggu konfirmasi pembayaran.';
    }
  }

  /// Riwayat pengiriman dari data nyata. Entri terlama dulu.
  List<Map<String, String>> get _riwayat {
    final list = <Map<String, String>>[];
    if (widget.tanggalPesan.isNotEmpty) {
      list.add({
        'waktu': widget.tanggalPesan,
        'judul': 'Pesanan Dibuat',
        'lokasi': 'PT Elite Sigmatech Industri',
      });
    }
    if (widget.noResi.isNotEmpty) {
      list.add({
        'waktu': widget.noResi,
        'judul': 'Pesanan Dikirim',
        'lokasi': widget.metode.isEmpty ? 'JNT Cargo' : widget.metode,
      });
    }
    if (widget.status == 'Selesai') {
      list.add({
        'waktu': '',
        'judul': 'Pesanan Sampai',
        'lokasi': 'Diterima oleh penerima',
      });
    }
    return list.reversed.toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.latar,
      appBar: const AppBarPutih(judul: ''),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          _barCari(),
          const SizedBox(height: 16),
          _kartuNavy(),
          const SizedBox(height: 22),
          const Text('Riwayat Pengiriman',
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.teksGelap)),
          const SizedBox(height: 16),
          _daftarRiwayat(),
          const SizedBox(height: 22),
          _kartuBantuan(),
        ],
      ),
    );
  }

  // --------------------------------------------------------------- bar cari
  Widget _barCari() {
    return Row(
      children: [
        Expanded(
          child: PillCari(
            hint: 'Masukkan Order ID atau nomor resi',
            controller: _cari,
            bisaDiketik: true,
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 96,
          child: TombolPil(
            teks: 'Lacak',
            tinggi: 48,
            radius: 999,
            onTap: _lacak,
          ),
        ),
      ],
    );
  }

  void _lacak() {
    final q = _cari.text.trim();
    if (q.isEmpty) return;
    if (q == widget.noPesanan ||
        (widget.noResi.isNotEmpty && q == widget.noResi)) {
      tampilkanToast(context, 'Pesanan ditemukan');
    } else {
      tampilkanToast(context, 'Pesanan tidak ditemukan',
          ikon: Icons.info_outline);
    }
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
          Row(
            children: [
              const Expanded(
                child: Kicker('Order ID', ukuran: 11.5, spasi: 2.2),
              ),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.navyTile,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.local_shipping_outlined,
                    size: 22, color: Color(0xFFB9C6DA)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(widget.noPesanan,
              style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Colors.white)),
          const SizedBox(height: 18),
          const Kicker('Status Terkini', ukuran: 11.5, spasi: 2.2),
          const SizedBox(height: 8),
          Text(_labelStatus,
              style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Colors.white)),
          const SizedBox(height: 6),
          Text(_subStatus,
              style: const TextStyle(
                  fontSize: 13.5, color: Color(0xFF9AA7BD))),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.navyInset,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.access_time,
                    size: 20, color: Color(0xFF7A8AA3)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Estimasi Tiba',
                          style: TextStyle(
                              fontSize: 12, color: Color(0xFF7A8AA3))),
                      const SizedBox(height: 3),
                      Text(
                        widget.status == 'Selesai'
                            ? 'Telah Tiba'
                            : 'Menunggu Pengiriman',
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- riwayat
  Widget _daftarRiwayat() {
    final riwayat = _riwayat;
    if (riwayat.isEmpty) {
      return const Text(
          'Belum ada riwayat pengiriman untuk pesanan ini.',
          style: TextStyle(fontSize: 14, color: AppColors.teksAbu));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: riwayat
          .asMap()
          .entries
          .map((e) => _barisRiwayat(
              e.value, e.key == 0, e.key == riwayat.length - 1))
          .toList(),
    );
  }

  Widget _barisRiwayat(Map<String, String> entri, bool terbaru, bool terakhir) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 30,
            child: Column(
              children: [
                _bolaRiwayat(terbaru),
                if (!terakhir)
                  Expanded(
                    child: Container(width: 2, color: AppColors.abuBatas),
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
                  if (entri['waktu']!.isNotEmpty)
                    Text(entri['waktu']!,
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.teksAbu)),
                  const SizedBox(height: 2),
                  Text(entri['judul']!,
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: terbaru
                              ? AppColors.biru
                              : AppColors.teksGelap)),
                  const SizedBox(height: 2),
                  Text(entri['lokasi']!,
                      style: const TextStyle(
                          fontSize: 13, color: AppColors.teksAbu)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bolaRiwayat(bool terbaru) {
    if (terbaru && _dikirim) {
      return Container(
        width: 26,
        height: 26,
        decoration:
            const BoxDecoration(color: AppColors.biru, shape: BoxShape.circle),
        child: const Icon(Icons.local_shipping_outlined,
            size: 14, color: Colors.white),
      );
    }
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.abuBatas, width: 1.6),
      ),
      child: const Icon(Icons.check, size: 14, color: AppColors.teksAbu),
    );
  }

  // ----------------------------------------------------------------- bantuan
  Widget _kartuBantuan() {
    return KartuPutih(
      padding: const EdgeInsets.all(16),
      radius: 16,
      onTap: () => tampilkanToast(context, 'Hubungi kami di WhatsApp',
          ikon: Icons.chat_bubble_outline),
      anak: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
                color: AppColors.biruMuda, shape: BoxShape.circle),
            child: const Center(
              child: Text('?',
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.biru)),
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Text('Butuh bantuan pengiriman?',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.teksGelap)),
          ),
          const Icon(Icons.chevron_right, color: AppColors.teksAbu),
        ],
      ),
    );
  }
}
