import 'package:flutter/material.dart';
import '../main.dart';
import 'login_screen.dart';
import 'main_shell.dart';

// L-01 Splash Screen
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _cekSesi();
  }

  Future<void> _cekSesi() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    final sesi = await api.ambilSesi();
    if (!mounted) return;
    // MainShell berisi bottom navigation: Home, Katalog, Pesanan, Profil.
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => sesi != null ? const MainShell() : const LoginScreen(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0B1526), Color(0xFF070C16)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(32, 24, 32, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Spacer(flex: 4),
                _badge(),
                const SizedBox(height: 36),
                Text('ELITE SIGMATECH',
                    style: gayaDisplay(30, spasi: 1.2, tinggi: 1.25)),
                Text('INDUSTRI',
                    style: gayaDisplay(30, spasi: 1.2, tinggi: 1.25)),
                const SizedBox(height: 14),
                const Text(
                  'Aluminium Product Catalog & Ordering',
                  style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF9AA7BD),
                      height: 1.5),
                ),
                const Spacer(flex: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('BUILT FOR INDUSTRY',
                        style: gayaKicker(11,
                            warna: const Color(0xFF6D7A90), spasi: 2)),
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFF2A3A55)),
                      ),
                      child: const Icon(Icons.arrow_forward,
                          color: Color(0xFF9AA7BD), size: 18),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Center(
                  child: Container(
                    width: 120,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A3A55),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Lencana Σ dengan glow biru.
  Widget _badge() {
    return Center(
      child: Container(
        width: 108,
        height: 108,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF17253D), Color(0xFF0B1424)],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF23344F)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x332F6BFF),
              blurRadius: 48,
              spreadRadius: 6,
            ),
          ],
        ),
        child: const Center(
          child: Text(
            'Σ',
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 60,
              color: Color(0xFFDCE6F5),
              fontWeight: FontWeight.w400,
              height: 1,
            ),
          ),
        ),
      ),
    );
  }
}
