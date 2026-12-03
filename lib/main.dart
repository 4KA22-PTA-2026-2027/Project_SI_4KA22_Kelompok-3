import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'services/api_service.dart';

void main() {
  runApp(const EliteSigmatechApp());
}

class EliteSigmatechApp extends StatelessWidget {
  const EliteSigmatechApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Elite Sigmatech',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: false,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.biru,
          primary: AppColors.biru,
          secondary: AppColors.navy,
        ),
        scaffoldBackgroundColor: AppColors.latar,
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.teksGelap,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.teksGelap,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.biru,
            foregroundColor: Colors.white,
            elevation: 0,
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.teksGelap,
            minimumSize: const Size(double.infinity, 56),
            side: const BorderSide(color: AppColors.abuBatas),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: AppColors.biru,
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.inputFill,
          hintStyle: const TextStyle(color: AppColors.teksAbu, fontSize: 15),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.abuInput),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.abuInput),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.biru, width: 1.5),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        snackBarTheme: const SnackBarThemeData(
          backgroundColor: AppColors.toast,
          behavior: SnackBarBehavior.floating,
        ),
        dividerTheme: const DividerThemeData(
          color: AppColors.abuGaris,
          thickness: 1,
          space: 1,
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

// Palet warna mengikuti desain "ELITE SIGMATECH INDUSTRY".
// Nama lama dipertahankan agar seluruh layar tetap merujuk token yang sama.
class AppColors {
  // Inti
  static const navy = Color(0xFF0A1220); // header / splash
  static const biru = Color(0xFF2F6BFF); // aksen utama
  static const biruMuda = Color(0xFFEAF1FE); // tile biru pucat
  static const hijau = Color(0xFF10A65B);
  static const merah = Color(0xFFD92D20);
  static const abu = Color(0xFF6B7280);
  static const latar = Color(0xFFF5F5F2);
  static const putih = Colors.white;

  // Turunan
  static const navyKartu = Color(0xFF0F1E33); // hero card
  static const navyTile = Color(0xFF16243F); // tile di atas navy
  static const navyInset = Color(0xFF0A1428); // panel di dalam navy
  static const biruPucat = Color(0xFF6E9BFF); // kicker di atas navy
  static const biruLembut = Color(0xFFEEF4FF); // chip terpilih
  static const hijauMuda = Color(0xFFE8F8F0);
  static const hijauTua = Color(0xFF17A05A);
  static const abuBatas = Color(0xFFE5E7EB);
  static const abuInput = Color(0xFFE4E7EC);
  static const abuGaris = Color(0xFFEEF0F3);
  static const abuIsi = Color(0xFFF1F3F5);
  static const abuKartu = Color(0xFFF5F7FA);
  static const inputFill = Color(0xFFF5F7FB);
  static const teksGelap = Color(0xFF1A1A1A);
  static const teksAbu = Color(0xFF8A94A6);
  static const nonaktif = Color(0xFFA9B6CB);
  static const toast = Color(0xFF2A2A2A);
}

// Gaya wordmark serif (khusus branding, bukan teks UI).
TextStyle gayaDisplay(
  double ukuran, {
  Color warna = Colors.white,
  FontWeight berat = FontWeight.w400,
  double spasi = 1.0,
  double tinggi = 1.15,
}) {
  return TextStyle(
    fontFamily: 'serif',
    fontSize: ukuran,
    color: warna,
    fontWeight: berat,
    letterSpacing: spasi,
    height: tinggi,
  );
}

// Label kecil kapital dengan spasi lebar (kicker / eyebrow).
TextStyle gayaKicker(
  double ukuran, {
  Color warna = AppColors.biruPucat,
  double spasi = 1.5,
  FontWeight berat = FontWeight.w700,
}) {
  return TextStyle(
    fontSize: ukuran,
    color: warna,
    fontWeight: berat,
    letterSpacing: spasi,
  );
}

// Helper format rupiah (SDD Bab 8: TH = H x J)
String formatRupiah(dynamic nilai) {
  final n = nilai is num ? nilai : (double.tryParse('$nilai') ?? 0);
  final s = n.toStringAsFixed(0);
  final buf = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    buf.write(s[i]);
    final sisa = s.length - 1 - i;
    if (sisa > 0 && sisa % 3 == 0) buf.write('.');
  }
  return 'Rp $buf';
}

// Helper konversi nilai dari API.
// mysqli mengembalikan semua kolom sebagai string, jadi data JSON dari backend
// bisa berupa String meskipun di database tipenya INT. Selalu lewatkan nilai
// API ke helper ini sebelum dipakai sebagai int/double agar tidak terjadi
// error "type 'String' is not a subtype of type 'int'".
int keInt(dynamic nilai, [int bawaan = 0]) {
  if (nilai is int) return nilai;
  if (nilai is num) return nilai.toInt();
  return int.tryParse('$nilai') ?? bawaan;
}

int? keIntAtauNull(dynamic nilai) {
  if (nilai == null) return null;
  if (nilai is int) return nilai;
  if (nilai is num) return nilai.toInt();
  return int.tryParse('$nilai');
}

double keDouble(dynamic nilai, [double bawaan = 0]) {
  if (nilai is num) return nilai.toDouble();
  return double.tryParse('$nilai') ?? bawaan;
}

bool keBool(dynamic nilai) {
  if (nilai is bool) return nilai;
  if (nilai is num) return nilai != 0;
  final s = '$nilai'.toLowerCase();
  return s == '1' || s == 'true' || s == 't';
}

// Ambil list dari respons API dengan aman (null atau tipe lain -> list kosong).
List<dynamic> keList(dynamic nilai) => nilai is List ? nilai : const [];

final api = ApiService();
