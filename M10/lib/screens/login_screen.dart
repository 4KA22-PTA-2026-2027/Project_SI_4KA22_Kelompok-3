import 'package:flutter/material.dart';
import '../main.dart';
import '../widgets/common.dart';
import 'register_screen.dart';
import 'main_shell.dart';

// L-02 Login Pelanggan (UC-11)
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  bool _obscure = true;

  Future<void> _login() async {
    if (_email.text.isEmpty || _password.text.isEmpty) {
      _pesan('Email dan password wajib diisi');
      return;
    }
    setState(() => _loading = true);
    final res = await api.post('auth.php?action=login', {
      'email': _email.text.trim(),
      'password': _password.text,
    });
    setState(() => _loading = false);
    if (!mounted) return;
    if (res['sukses'] == true) {
      await api.simpanSesi(res['pelanggan']);
      if (!mounted) return;
      // Masuk ke MainShell supaya bottom navigation (Home, Katalog, Pesanan,
      // Profil) tersedia, bukan langsung ke HomeScreen.
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainShell()), (r) => false);
    } else {
      _pesan('${res['pesan'] ?? 'Login gagal'}');
    }
  }

  void _pesan(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tinggiLayar = MediaQuery.of(context).size.height;
    return Scaffold(
      backgroundColor: AppColors.navy,
      body: Column(
        children: [
          HeaderBrand(tinggi: (tinggiLayar * 0.34).clamp(210.0, 300.0)),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(28, 30, 28, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Kicker('CUSTOMER PORTAL',
                        warna: AppColors.biru, ukuran: 11.5, spasi: 1.6),
                    const SizedBox(height: 10),
                    const Text('Selamat Datang',
                        style: TextStyle(
                            fontSize: 30,
                            height: 1.2,
                            fontWeight: FontWeight.w800,
                            color: AppColors.teksGelap)),
                    const SizedBox(height: 8),
                    const Text(
                      'Masuk untuk melihat katalog, dan melakukan pemesanan.',
                      style: TextStyle(
                          fontSize: 14.5,
                          height: 1.5,
                          color: AppColors.teksAbu),
                    ),
                    const SizedBox(height: 26),
                    const LabelField('Email'),
                    TextField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      style: const TextStyle(fontSize: 15),
                      decoration: const InputDecoration(
                          hintText: 'nama@email.com'),
                    ),
                    const SizedBox(height: 18),
                    const LabelField('Password'),
                    TextField(
                      controller: _password,
                      obscureText: _obscure,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _loading ? null : _login(),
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
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => _pesan(
                            'Silakan hubungi admin untuk reset password'),
                        child: const Text('Lupa Password?',
                            style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.biru)),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TombolPil(
                      teks: 'Masuk',
                      memuat: _loading,
                      onTap: _login,
                    ),
                    const SizedBox(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Belum memiliki akun? ',
                            style: TextStyle(
                                fontSize: 14, color: AppColors.teksAbu)),
                        GestureDetector(
                          onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) => const RegisterScreen())),
                          child: const Text('Daftar',
                              style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.biru)),
                        ),
                      ],
                    ),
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
