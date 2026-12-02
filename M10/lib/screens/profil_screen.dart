import 'package:flutter/material.dart';
import '../main.dart';
import '../widgets/common.dart';
import 'login_screen.dart';
import 'edit_profil_screen.dart';

// L-16 Profil Pelanggan (UC-11)
class ProfilScreen extends StatefulWidget {
  final bool diTab;

  const ProfilScreen({super.key, this.diTab = false});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  Map<String, dynamic>? _sesi;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final sesi = await api.ambilSesi();
    if (!mounted) return;
    if (sesi == null) {
      setState(() => _sesi = null);
      return;
    }

    // Tampilkan dulu data sesi agar layar langsung terisi.
    setState(() => _sesi = sesi);

    // Ambil data terbaru dari server (auth.php?action=detail) supaya perubahan
    // yang dilakukan di perangkat lain juga tampil.
    final id = keIntAtauNull(sesi['id_pelanggan']);
    if (id == null) return;
    final res = await api.get('auth.php?action=detail&id_pelanggan=$id');
    if (!mounted) return;
    if (res['sukses'] == true && res['pelanggan'] is Map<String, dynamic>) {
      final terbaru = res['pelanggan'] as Map<String, dynamic>;
      setState(() => _sesi = terbaru);
      await api.simpanSesi(terbaru);
    }
  }

  String get _namaTampil {
    final n = '${_sesi?['nama'] ?? ''}'.trim();
    return n.isEmpty ? 'Belum Masuk' : n;
  }

  String get _emailTampil {
    final e = '${_sesi?['email'] ?? ''}'.trim();
    return e.isEmpty ? '-' : e;
  }

  String get _teleponTampil {
    final t = '${_sesi?['no_telepon'] ?? ''}'.trim();
    return t.isEmpty ? '-' : t;
  }

  // Inisial avatar (maksimal dua huruf). Aman untuk nama kosong.
  String get _inisial {
    final bagian = _namaTampil
        .trim()
        .split(RegExp(r'\s+'))
        .where((b) => b.isNotEmpty)
        .toList();
    if (bagian.isEmpty) return '?';
    if (bagian.length == 1) {
      final s = bagian.first;
      return s.length >= 2
          ? s.substring(0, 2).toUpperCase()
          : s.toUpperCase();
    }
    return '${bagian.first[0]}${bagian[1][0]}'.toUpperCase();
  }

  Future<void> _keluar() async {
    await api.hapusSesi();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false);
  }

  Future<void> _bukaEdit() async {
    // Kirim data sesi yang sudah tampil di layar ini supaya form Edit Profil
    // langsung terisi dan bisa diketik, tanpa menunggu permintaan ke server.
    final berubah = await Navigator.of(context).push<bool>(MaterialPageRoute(
      builder: (_) => EditProfilScreen(awal: _sesi),
    ));
    if (!mounted) return;
    if (berubah == true) await _muat();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.latar,
      appBar: AppBarPutih(
        judul: 'Profil',
        tampilkanKembali: !widget.diTab,
        aksi: const [SizedBox(width: 12)],
      ),
      body: RefreshIndicator(
        color: AppColors.biru,
        onRefresh: _muat,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 28),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            _kepala(),
            Transform.translate(
              offset: const Offset(0, -58),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _menuKartu(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------------------- kepala
  Widget _kepala() {
    return Container(
      width: double.infinity,
      color: AppColors.navy,
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 96),
      child: Column(
        children: [
          Container(
            width: 112,
            height: 112,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF3C7BFF), Color(0xFF2A62E8)],
              ),
              borderRadius: BorderRadius.circular(26),
            ),
            child: Center(
              child: Text(
                _inisial,
                style: const TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            _namaTampil,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _emailTampil,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14.5, color: Color(0xFF9AA7BD)),
          ),
          const SizedBox(height: 4),
          Text(
            _teleponTampil,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14.5, color: Color(0xFF9AA7BD)),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------------- menu
  Widget _menuKartu() {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _baris(Icons.person_outline, 'Edit Profile', _bukaEdit),
          _pemisah(),
          _baris(Icons.location_on_outlined, 'Alamat Tersimpan', () {
            final a = '${_sesi?['alamat'] ?? ''}'.trim();
            _info(a.isEmpty ? 'Belum ada alamat tersimpan' : a);
          }),
          _pemisah(),
          _baris(Icons.credit_card, 'Informasi Pembayaran', () {
            _info('Pembayaran dilakukan via transfer bank BCA a.n. '
                'PT Elite Sigmatech Industri, No. Rek 1234567890.');
          }),
          _pemisah(),
          _baris(Icons.inventory_2_outlined, 'Riwayat Pesanan', () {
            tampilkanToast(context, 'Buka tab Pesanan di menu bawah',
                ikon: Icons.info_outline);
          }),
          _pemisah(),
          _baris(Icons.lock_outline, 'Ubah Password', _showUbahPassword),
          _pemisah(),
          _baris(Icons.help_outline, 'Bantuan & Dukungan', () {
            _info('Hubungi kami melalui WhatsApp untuk bantuan terkait pesanan.');
          }),
          _pemisah(),
          _baris(Icons.logout, 'Keluar', _keluar, merah: true),
        ],
      ),
    );
  }

  Widget _pemisah() {
    return const Divider(height: 1, thickness: 1, color: AppColors.abuGaris);
  }

  Widget _baris(IconData ikon, String label, VoidCallback onTap,
      {bool merah = false}) {
    final warna = merah ? AppColors.merah : AppColors.teksGelap;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: merah ? const Color(0x14D92D20) : AppColors.abuIsi,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(ikon,
                  size: 22,
                  color: merah ? AppColors.merah : const Color(0xFF4A5568)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: warna,
                ),
              ),
            ),
            const Icon(Icons.chevron_right, size: 22, color: AppColors.nonaktif),
          ],
        ),
      ),
    );
  }

  void _info(String pesan) {
    showDialog(
        context: context,
        builder: (_) => AlertDialog(
              title: const Text('Informasi'),
              content: Text(pesan),
              actions: [
                TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Tutup')),
              ],
            ));
  }

  void _showUbahPassword() {
    final lama = TextEditingController();
    final baru = TextEditingController();
    showDialog(
        context: context,
        builder: (_) => AlertDialog(
              title: const Text('Ubah Password'),
              content: Column(mainAxisSize: MainAxisSize.min, children: [
                TextField(
                    controller: lama,
                    obscureText: true,
                    decoration:
                        const InputDecoration(hintText: 'Password Lama')),
                const SizedBox(height: 12),
                TextField(
                    controller: baru,
                    obscureText: true,
                    decoration: const InputDecoration(
                        hintText: 'Password Baru (min. 8 karakter)')),
              ]),
              actions: [
                TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Batal')),
                ElevatedButton(
                    onPressed: () async {
                      if (lama.text.isEmpty || baru.text.length < 8) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text(
                                    'Password baru minimal 8 karakter')));
                        return;
                      }
                      final id = keIntAtauNull(_sesi?['id_pelanggan']);
                      if (id == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content:
                                    Text('Sesi tidak valid, silakan masuk ulang')));
                        return;
                      }
                      final res = await api.put(
                          'auth.php?action=password&id_pelanggan=$id', {
                        'password_lama': lama.text,
                        'password_baru': baru.text,
                      });
                      if (!mounted) return;
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(
                              res['pesan'] ?? 'Gagal mengubah password')));
                    },
                    child: const Text('Simpan')),
              ],
            ));
  }
}
