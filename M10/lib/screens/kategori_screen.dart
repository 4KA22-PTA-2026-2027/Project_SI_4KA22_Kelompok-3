import 'package:flutter/material.dart';
import '../main.dart';
import '../widgets/common.dart';
import 'produk_list_screen.dart';

// L-06/L-07 Daftar Kategori & Subkategori (UC-01, UC-04)
class KategoriScreen extends StatefulWidget {
  final Map<String, dynamic>? kategori;
  const KategoriScreen({super.key, this.kategori});

  @override
  State<KategoriScreen> createState() => _KategoriScreenState();
}

class _KategoriScreenState extends State<KategoriScreen> {
  @override
  Widget build(BuildContext context) {
    final k = widget.kategori;
    final namaKategori = '${k?['nama_kategori'] ?? 'Kategori'}';
    final deskripsi = '${k?['deskripsi'] ?? ''}'.trim();
    final daftarSub = keList(k?['subkategori']);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const AppBarPutih(judul: 'Katalog'),
      body: k == null
          ? const Center(
              child: Text('Kategori belum tersedia',
                  style: TextStyle(color: AppColors.teksAbu)))
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              children: [
                // Breadcrumb
                Row(
                  children: [
                    const Text('Katalog',
                        style: TextStyle(
                            fontSize: 13, color: AppColors.teksAbu)),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6),
                      child: Icon(Icons.chevron_right,
                          size: 15, color: AppColors.teksAbu),
                    ),
                    Text(namaKategori,
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.teksGelap)),
                  ],
                ),
                const SizedBox(height: 16),
                // Hero navy
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: AppColors.navyKartu,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Kicker('KATEGORI PRODUK',
                          ukuran: 11.5, spasi: 1.5),
                      const SizedBox(height: 12),
                      Text(
                        namaKategori,
                        style: const TextStyle(
                            fontSize: 32,
                            height: 1.15,
                            fontWeight: FontWeight.w800,
                            color: Colors.white),
                      ),
                      if (deskripsi.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          deskripsi,
                          style: const TextStyle(
                              fontSize: 14,
                              height: 1.5,
                              color: Color(0xFFBFC8D6)),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 26),
                const Text('Pilih Subkategori',
                    style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: AppColors.teksGelap)),
                const SizedBox(height: 6),
                Text(
                  '${daftarSub.length} subkategori tersedia untuk $namaKategori',
                  style: const TextStyle(
                      fontSize: 13.5, color: AppColors.teksAbu),
                ),
                const SizedBox(height: 16),
                ...List.generate(daftarSub.length, (i) {
                  final s = daftarSub[i];
                  final namaSub = '${s['nama_subkategori'] ?? ''}';
                  final nomor = '${i + 1}'.padLeft(2, '0');
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: KartuPutih(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      radius: 14,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ProdukListScreen(
                            idSubkategori: keInt(s['id_subkategori']),
                            judul: namaSub,
                            breadcrumb: 'Katalog › $namaKategori › $namaSub',
                          ),
                        ),
                      ),
                      anak: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppColors.biruMuda,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Center(
                              child: Text(
                                nomor,
                                style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.biru),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(namaSub,
                                    style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.teksGelap)),
                                const SizedBox(height: 2),
                                const Text('Lihat produk',
                                    style: TextStyle(
                                        fontSize: 12.5,
                                        color: AppColors.teksAbu)),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right,
                              size: 20, color: AppColors.teksAbu),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
    );
  }
}
