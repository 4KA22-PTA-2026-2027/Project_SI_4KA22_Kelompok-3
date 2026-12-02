import 'package:flutter/material.dart';
import '../main.dart';
import '../widgets/common.dart';

// L-18 Notifikasi (KF-11)
class NotifikasiScreen extends StatefulWidget {
  const NotifikasiScreen({super.key});

  @override
  State<NotifikasiScreen> createState() => _NotifikasiScreenState();
}

class _NotifikasiScreenState extends State<NotifikasiScreen> {
  List notifikasi = [];
  bool _loading = true;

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
        'notifikasi.php?action=daftar&id_pelanggan=${keInt(sesi['id_pelanggan'])}');
    if (!mounted) return;
    if (res['sukses'] == true) {
      setState(() {
        notifikasi = keList(res['notifikasi']);
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
    }
    // Tandai sudah dibaca setelah daftar ditampilkan.
    await api.put(
        'notifikasi.php?action=baca&id_pelanggan=${keInt(sesi['id_pelanggan'])}',
        {});
  }

  int get _jumlahBelum =>
      notifikasi.where((n) => !keBool(n['sudah_dibaca'])).length;

  String _waktuTeks(String raw) {
    final d = DateTime.tryParse(raw.replaceFirst(' ', 'T'));
    if (d == null) return raw;
    final jam = d.hour.toString().padLeft(2, '0');
    final menit = d.minute.toString().padLeft(2, '0');
    return '${d.day} ${_bulan[(d.month - 1).clamp(0, 11)]} ${d.year} • $jam:$menit';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.latar,
      appBar: const AppBarPutih(
        judul: 'Notifikasi',
        tampilkanGaris: true,
        aksi: [SizedBox(width: 12)],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : notifikasi.isEmpty
              ? _kosong()
              : RefreshIndicator(
                  color: AppColors.biru,
                  onRefresh: _muat,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                    children: [
                      if (_jumlahBelum > 0) ...[
                        Text('$_jumlahBelum notifikasi belum dibaca',
                            style: const TextStyle(
                                fontSize: 13, color: AppColors.teksAbu)),
                        const SizedBox(height: 12),
                      ],
                      ...notifikasi.map<Widget>((n) => _kartuNotifikasi(n)),
                    ],
                  ),
                ),
    );
  }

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
                child: const Icon(Icons.notifications_none,
                    size: 38, color: AppColors.biru),
              ),
              const SizedBox(height: 18),
              const Text('Belum ada notifikasi',
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.teksGelap)),
              const SizedBox(height: 8),
              const Text(
                  'Informasi status pesanan dan pembayaran akan muncul di sini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: AppColors.teksAbu)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _kartuNotifikasi(dynamic n) {
    final belum = !keBool(n['sudah_dibaca']);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: belum ? AppColors.biru : AppColors.abuGaris,
              width: belum ? 1.4 : 1),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                  color: AppColors.biruMuda, shape: BoxShape.circle),
              child: const Icon(Icons.notifications_none,
                  size: 20, color: AppColors.biru),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${n['no_pesanan'] ?? 'Notifikasi'}',
                          style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.teksGelap),
                        ),
                      ),
                      if (belum)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                              color: AppColors.biru, shape: BoxShape.circle),
                        ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text('${n['pesan'] ?? ''}',
                      style: const TextStyle(
                          fontSize: 14,
                          height: 1.55,
                          color: AppColors.teksAbu)),
                  const SizedBox(height: 8),
                  Text(_waktuTeks('${n['waktu'] ?? ''}'),
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.nonaktif)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
