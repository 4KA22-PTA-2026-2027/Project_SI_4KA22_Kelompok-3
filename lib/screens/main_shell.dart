import 'package:flutter/material.dart';
import '../widgets/common.dart';
import 'home_screen.dart';
import 'katalog_screen.dart';
import 'pesanan_screen.dart';
import 'profil_screen.dart';

// Navigasi bawah dengan 4 menu: Home, Katalog, Pesanan, Profil (SRS 7.1)
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  final _pages = <Widget>[
    const HomeScreen(),
    const KatalogScreen(diTab: true),
    const PesananScreen(diTab: true),
    ProfilScreen(diTab: true),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: BottomNavElite(
        indeks: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}
