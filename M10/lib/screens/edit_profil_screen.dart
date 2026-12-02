import 'package:flutter/material.dart';
import '../main.dart';
import '../widgets/common.dart';

// L-17 Edit Profil (UC-11)
// Form sengaja TIDAK ditahan oleh proses memuat data. Data sesi yang sudah ada
// langsung dipakai untuk mengisi form, lalu data terbaru diambil dari server di
// latar belakang. Dengan begitu form selalu bisa diketik walaupun jaringan
// lambat, server mati, atau sesi tersimpan belum lengkap.
class EditProfilScreen extends StatefulWidget {
  /// Data sesi awal dari halaman Profil (opsional) agar form langsung terisi.
  final Map<String, dynamic>? awal;

  const EditProfilScreen({super.key, this.awal});

  @override
  State<EditProfilScreen> createState() => _EditProfilScreenState();
}

class _EditProfilScreenState extends State<EditProfilScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _telepon = TextEditingController();
  final _alamat = TextEditingController();

  // Nilai terakhir yang berasal dari sesi/server. Dipakai untuk mendeteksi
  // apakah pengguna sudah mulai mengetik, supaya ketikannya tidak ditimpa
  // saat respons server datang.
  String _awalNama = '';
  String _awalEmail = '';
  String _awalTelepon = '';
  String _awalAlamat = '';

  bool _memuat = false; // indikator tipis saat menyegarkan data dari server
  bool _menyimpan = false;
  int? _id;
  String? _pesanGalat;

  @override
  void initState() {
    super.initState();
    // Avatar inisial ikut berubah saat nama diketik.
    _nama.addListener(_segarkanInisial);
    _isiDariSesi(widget.awal);
    _muatDataServer();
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

  bool get _belumDiketik =>
      _nama.text == _awalNama &&
      _email.text == _awalEmail &&
      _telepon.text == _awalTelepon &&
      _alamat.text == _awalAlamat;

  void _isiDariSesi(Map<String, dynamic>? sesi) {
    if (sesi == null) return;
    _id ??= keIntAtauNull(sesi['id_pelanggan']);
    _awalNama = '${sesi['nama'] ?? ''}';
    _awalEmail = '${sesi['email'] ?? ''}';
    _awalTelepon = '${sesi['no_telepon'] ?? ''}';
    _awalAlamat = '${sesi['alamat'] ?? ''}';
    _nama.text = _awalNama;
    _email.text = _awalEmail;
    _telepon.text = _awalTelepon;
    _alamat.text = _awalAlamat;
  }

  Future<void> _muatDataServer() async {
    if (mounted) {
      setState(() {
        _memuat = true;
        _pesanGalat = null;
      });
    }
    try {
      final sesi = widget.awal ?? await api.ambilSesi();
      if (!mounted) return;
      if (sesi == null) {
        setState(() {
          _memuat = false;
          _pesanGalat = 'Sesi tidak ditemukan. Silakan masuk ulang.';
        });
        return;
      }

      if (_id == null) {
        setState(() => _isiDariSesi(sesi));
      }

      final id = _id;
      if (id == null) {
        setState(() => _memuat = false);
        return;
      }

      final res = await api.get('auth.php?action=detail&id_pelanggan=$id');
      if (!mounted) return;
      if (res['sukses'] == true && res['pelanggan'] is Map<String, dynamic>) {
        final p = res['pelanggan'] as Map<String, dynamic>;
        setState(() {
          _id = keIntAtauNull(p['id_pelanggan']) ?? _id;
          // Jangan timpa apa yang sudah diketik pengguna.
          if (_belumDiketik) {
            _awalNama = '${p['nama'] ?? _awalNama}';
            _awalEmail = '${p['email'] ?? _awalEmail}';
            _awalTelepon = '${p['no_telepon'] ?? _awalTelepon}';
            _awalAlamat = '${p['alamat'] ?? _awalAlamat}';
            _nama.text = _awalNama;
            _email.text = _awalEmail;
            _telepon.text = _awalTelepon;
            _alamat.text = _awalAlamat;
          }
          _memuat = false;
        });
      } else {
        // Server tidak terjangkau: form tetap bisa diedit dari data sesi.
        setState(() => _memuat = false);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _memuat = false;
          _pesanGalat = 'Data terbaru gagal dimuat. Form tetap bisa diedit.';
        });
      }
    }
  }

  Future<void> _simpan() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    // Cadangan: bila id belum didapat (mis. sesi lama), ambil ulang.
    if (_id == null) {
      final sesi = await api.ambilSesi();
      _id = keIntAtauNull(sesi?['id_pelanggan']);
    }
    if (_id == null) {
      if (!mounted) return;
      tampilkanToast(context, 'Sesi tidak valid, silakan masuk ulang',
          ikon: Icons.error_outline);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _menyimpan = true);

    try {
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
        tampilkanToast(
            context, '${res['pesan'] ?? 'Gagal memperbarui profil'}',
            ikon: Icons.error_outline);
      }
    } catch (_) {
      // Tanpa ini, tombol Simpan akan tertahan nonaktif selamanya bila
      // koneksi gagal (mis. timeout).
      if (!mounted) return;
      setState(() => _menyimpan = false);
      tampilkanToast(context, 'Gagal terhubung ke server. Coba lagi.',
          ikon: Icons.error_outline);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.latar,
      appBar: const AppBarPutih(judul: 'Edit Profil'),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                children: [
                  if (_memuat)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 10),
                      child: LinearProgressIndicator(minHeight: 3),
                    ),
                  if (_pesanGalat != null) ...[
                    _bannerGalat(_pesanGalat!),
                    const SizedBox(height: 12),
                  ],
                  _kepala(),
                  const SizedBox(height: 22),
                  _kartuDataPribadi(),
                  const SizedBox(height: 14),
                  _kartuAlamat(),
                ],
              ),
            ),
            // Tombol simpan selalu terlihat dan ikut naik saat keyboard muncul.
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
              child: SafeArea(
                top: false,
                child: TombolPil(
                  teks: 'Simpan Perubahan',
                  tinggi: 54,
                  radius: 14,
                  memuat: _menyimpan,
                  onTap: _menyimpan ? null : _simpan,
                ),
              ),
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

  Widget _bannerGalat(String pesan) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0x14D92D20),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, size: 18, color: AppColors.merah),
          const SizedBox(width: 10),
          Expanded(
            child: Text(pesan,
                style: const TextStyle(
                    fontSize: 12.5, height: 1.4, color: AppColors.merah)),
          ),
        ],
      ),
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
            enabled: !_menyimpan,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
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
            enabled: !_menyimpan,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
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
            enabled: !_menyimpan,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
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
            enabled: !_menyimpan,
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
}
