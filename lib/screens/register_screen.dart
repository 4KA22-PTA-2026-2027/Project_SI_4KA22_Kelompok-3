import 'package:flutter/material.dart';
import '../main.dart';
import '../widgets/common.dart';
import 'login_screen.dart';

// L-03 Registrasi Akun (UC-11)
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nama = TextEditingController();
  final _telepon = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _konfirmasi = TextEditingController();
  bool _loading = false;
  bool _obscure = true;

  Future<void> _daftar() async {
    if (_nama.text.isEmpty ||
        _telepon.text.isEmpty ||
        _email.text.isEmpty ||
        _password.text.isEmpty) {
      _pesan('Semua kolom wajib diisi');
      return;
    }
    if (_password.text.length < 8) {
      _pesan('Password minimal 8 karakter');
      return;
    }
    if (_password.text != _konfirmasi.text) {
      _pesan('Password tidak sesuai');
      return;
    }
    setState(() => _loading = true);
    final res = await api.post('auth.php?action=register', {
      'nama': _nama.text.trim(),
      'email': _email.text.trim(),
      'no_telepon': _telepon.text.trim(),
      'password': _password.text,
    });
    setState(() => _loading = false);
    if (!mounted) return;
    if (res['sukses'] == true) {
      _pesan('Registrasi berhasil, silakan masuk');
      Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const LoginScreen()));
    } else {
      _pesan('${res['pesan'] ?? 'Registrasi gagal'}');
    }
  }

  void _pesan(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void dispose() {
    _nama.dispose();
    _telepon.dispose();
    _email.dispose();
    _password.dispose();
    _konfirmasi.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tinggiLayar = MediaQuery.of(context).size.height;
    return Scaffold(
      backgroundColor: AppColors.navy,
      body: Column(
        children: [
          HeaderBrand(tinggi: (tinggiLayar * 0.29).clamp(180.0, 260.0)),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Kicker('AKUN BARU',
                        warna: AppColors.biru, ukuran: 11.5, spasi: 1.5),
                    const SizedBox(height: 10),
                    const Text('Buat Akun',
                        style: TextStyle(
                            fontSize: 30,
                            height: 1.2,
                            fontWeight: FontWeight.w800,
                            color: AppColors.teksGelap)),
                    const SizedBox(height: 8),
                    const Text(
                      'Daftarkan akun Anda untuk mulai memesan.',
                      style: TextStyle(
                          fontSize: 14.5,
                          height: 1.5,
                          color: AppColors.teksAbu),
                    ),
                    const SizedBox(height: 24),
                    const LabelField('Nama Lengkap'),
                    TextField(
                      controller: _nama,
                      textInputAction: TextInputAction.next,
                      style: const TextStyle(fontSize: 15),
                      decoration: const InputDecoration(
                          hintText: 'Masukkan nama lengkap'),
                    ),
                    const SizedBox(height: 16),
                    const LabelField('Nomor Telepon'),
                    TextField(
                      controller: _telepon,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      style: const TextStyle(fontSize: 15),
                      decoration: const InputDecoration(
                          hintText: '+62 812 0000 0000'),
                    ),
                    const SizedBox(height: 16),
                    const LabelField('Email'),
                    TextField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      style: const TextStyle(fontSize: 15),
                      decoration: const InputDecoration(
                          hintText: 'nama@perusahaan.com'),
                    ),
                    const SizedBox(height: 16),
                    const LabelField('Password'),
                    TextField(
                      controller: _password,
                      obscureText: _obscure,
                      textInputAction: TextInputAction.next,
                      style: const TextStyle(fontSize: 15),
                      decoration: InputDecoration(
                        hintText: 'Minimal 8 karakter',
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscure
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 20,
                            color: AppColors.teksAbu,
                          ),
                          onPressed: () =>
                              setState(() => _obscure = !_obscure),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const LabelField('Konfirmasi Password'),
                    TextField(
                      controller: _konfirmasi,
                      obscureText: _obscure,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _loading ? null : _daftar(),
                      style: const TextStyle(fontSize: 15),
                      decoration: const InputDecoration(
                          hintText: 'Ulangi password'),
                    ),
                    const SizedBox(height: 26),
                    TombolPil(
                      teks: 'Daftar Sekarang',
                      memuat: _loading,
                      onTap: _daftar,
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Sudah memiliki akun? ',
                            style: TextStyle(
                                fontSize: 14, color: AppColors.teksAbu)),
                        GestureDetector(
                          onTap: () => Navigator.of(context).maybePop(),
                          child: const Text('Masuk',
                              style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.biru)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
