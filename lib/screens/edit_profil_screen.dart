import 'package:flutter/material.dart';
import '../main.dart';
import '../widgets/common.dart';

// L-17 Edit Profil (UC-11)
// Data diambil ulang dari server (auth.php?action=detail) supaya form selalu
// berisi data terbaru, bukan cache shared_preferences yang bisa sudah usang.
class EditProfilScreen extends StatefulWidget {
  const EditProfilScreen({super.key});

  @override
  State<EditProfilScreen> createState() => _EditProfilScreenState();
}

class _EditProfilScreenState extends State<EditProfilScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _telepon = TextEditingController();
  final _alamat = TextEditingController();

  bool _memuat = true;
  bool _menyimpan = false;
  int? _id;
  String? _pesanGalat;

  @override
  void initState() {
    super.initState();
    // Avatar inisial ikut berubah saat nama diketik.
    _nama.addListener(_segarkanInisial);
    _isiData();
  }

  void _segarkanInisial() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _nama.removeListener(_segarkanInisial);
    _nama.dispose();
    _email.dispose();
    _telepon.dispose();
    _alamat.dispose();
    super.dispose();
  }

  Future<void> _isiData() async {
    try {
      final sesi = await api.ambilSesi();
      if (!mounted) return;
      if (sesi == null) {
        setState(() {
          _memuat = false;
          _pesanGalat = 'Sesi tidak ditemukan, silakan masuk ulang';
        });
        return;
      }

      final id = keIntAtauNull(sesi['id_pelanggan']);

      // Tampilkan dulu isi sesi agar layar tidak kosong saat menunggu server.
      setState(() {
        _id = id;
        _nama.text = '${sesi['nama'] ?? ''}';
        _email.text = '${sesi['email'] ?? ''}';
        _telepon.text = '${sesi['no_telepon'] ?? ''}';
        _alamat.text = '${sesi['alamat'] ?? ''}';
      });

      if (id == null) {
        setState(() => _memuat = false);
        return;
      }

      final res = await api.get('auth.php?action=detail&id_pelanggan=$id');
      if (!mounted) return;
      if (res['sukses'] == true && res['pelanggan'] is Map<String, dynamic>) {
        final p = res['pelanggan'] as Map<String, dynamic>;
        setState(() {
          _nama.text = '${p['nama'] ?? _nama.text}';
          _email.text = '${p['email'] ?? _email.text}';
          _telepon.text = '${p['no_telepon'] ?? _telepon.text}';
          _alamat.text = '${p['alamat'] ?? ''}';
          _memuat = false;
        });
      } else {
        // Server tidak terjangkau: tetap bisa mengedit dari data sesi.
        setState(() => _memuat = false);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _memuat = false;
          _pesanGalat = 'Gagal memuat data. Silakan coba lagi.';
        });
      }
    }
  }

  Future<void> _simpan() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_id == null) {
      tampilkanToast(context, 'Sesi tidak valid, silakan masuk ulang',
          ikon: Icons.error_outline);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _menyimpan = true);

    final res = await api.put('auth.php?action=profil&id_pelanggan=$_id', {
      'nama': _nama.text.trim(),
      'email': _email.text.trim(),
      'no_telepon': _telepon.text.trim(),
      'alamat': _alamat.text.trim(),
    });
    if (!mounted) return;
    setState(() => _menyimpan = false);

    if (res['sukses'] == true) {
      // Simpan sesi dari data yang dikembalikan server (sumber kebenaran),
      // bukan dari teks yang diketik pengguna.
      final lama = await api.ambilSesi();
      if (lama != null && mounted) {
        final baru = res['pelanggan'] is Map<String, dynamic>
            ? res['pelanggan'] as Map<String, dynamic>
            : <String, dynamic>{
                ...lama,
                'nama': _nama.text.trim(),
                'email': _email.text.trim(),
                'no_telepon': _telepon.text.trim(),
                'alamat': _alamat.text.trim(),
              };
        await api.simpanSesi(baru);
      }
      if (!mounted) return;
      tampilkanToast(context, 'Profil berhasil diperbarui');
      Navigator.of(context).pop(true);
    } else {
      if (!mounted) return;
      tampilkanToast(context, '${res['pesan'] ?? 'Gagal memperbarui profil'}',
          ikon: Icons.error_outline);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.latar,
      appBar: const AppBarPutih(judul: 'Edit Profil'),
      body: _memuat
          ? const Center(child: CircularProgressIndicator())
          : _pesanGalat != null
              ? _galat()
              : Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                    children: [
                      _kepala(),
                      const SizedBox(height: 22),
                      _kartuDataPribadi(),
                      const SizedBox(height: 14),
                      _kartuAlamat(),
                      const SizedBox(height: 24),
                      TombolPil(
                        teks: 'Simpan Perubahan',
                        tinggi: 54,
                        radius: 14,
                        memuat: _menyimpan,
                        onTap: _menyimpan ? null : _simpan,
                      ),
                    ],
                  ),
                ),
    );
  }

  // -------------------------------------------------------------- kepala
  Widget _kepala() {
    final nama = _nama.text.trim();
    final inisial = nama.isEmpty ? '?' : nama[0].toUpperCase();
    return Column(
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF3C7BFF), Color(0xFF2A62E8)],
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Center(
            child: Text(inisial,
                style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: Colors.white)),
          ),
        ),
        const SizedBox(height: 12),
        const Text('Foto profil menggunakan inisial nama Anda',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, color: AppColors.teksAbu)),
      ],
    );
  }

  // ------------------------------------------------------------- kartu form
  Widget _kartuDataPribadi() {
    return KartuPutih(
      padding: const EdgeInsets.all(20),
      radius: 18,
      anak: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Data Pribadi',
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.teksGelap)),
          const SizedBox(height: 18),
          const LabelField('Nama Lengkap'),
          TextFormField(
            controller: _nama,
            textCapitalization: TextCapitalization.words,
            maxLength: 30,
            decoration: const InputDecoration(
              hintText: 'Nama lengkap',
              counterText: '',
            ),
            validator: (v) {
              final t = (v ?? '').trim();
              if (t.isEmpty) return 'Nama wajib diisi';
              if (t.length < 3) return 'Nama minimal 3 karakter';
              return null;
            },
          ),
          const SizedBox(height: 16),
          const LabelField('Email'),
          TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            maxLength: 50,
            decoration: const InputDecoration(
              hintText: 'nama@email.com',
              counterText: '',
            ),
            validator: (v) {
              final t = (v ?? '').trim();
              if (t.isEmpty) return 'Email wajib diisi';
              final pola = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]{2,}$');
              if (!pola.hasMatch(t)) return 'Format email tidak valid';
              return null;
            },
          ),
          const SizedBox(height: 16),
          const LabelField('Nomor Telepon'),
          TextFormField(
            controller: _telepon,
            keyboardType: TextInputType.phone,
            maxLength: 20,
            decoration: const InputDecoration(
              hintText: '08xxxxxxxxxx',
              counterText: '',
            ),
            validator: (v) {
              final t = (v ?? '').trim();
              if (t.isEmpty) return 'Nomor telepon wajib diisi';
              final pola = RegExp(r'^[0-9+\-\s()]{6,20}$');
              if (!pola.hasMatch(t)) return 'Nomor telepon tidak valid';
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _kartuAlamat() {
    return KartuPutih(
      padding: const EdgeInsets.all(20),
      radius: 18,
      anak: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Alamat Pengiriman',
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.teksGelap)),
          const SizedBox(height: 18),
          TextFormField(
            controller: _alamat,
            maxLines: 4,
            maxLength: 1000,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'Jalan, nomor, kelurahan, kota, kode pos',
              alignLabelWithHint: true,
              counterText: '',
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Alamat ini dipakai sebagai alamat pengiriman default saat checkout.',
            style: TextStyle(fontSize: 12, height: 1.5, color: AppColors.teksAbu),
          ),
        ],
      ),
    );
  }

  Widget _galat() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                  color: Color(0x14D92D20), shape: BoxShape.circle),
              child: const Icon(Icons.error_outline,
                  size: 34, color: AppColors.merah),
            ),
            const SizedBox(height: 16),
            Text(_pesanGalat!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14.5, color: AppColors.teksAbu)),
          ],
        ),
      ),
    );
  }
}
