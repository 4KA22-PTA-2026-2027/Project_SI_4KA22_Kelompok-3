import 'package:flutter/material.dart';
import '../main.dart';
import '../services/api_service.dart';
import '../widgets/common.dart';
import 'menunggu_pembayaran_screen.dart';

// L-11 Checkout (UC-03)
class CheckoutScreen extends StatefulWidget {
  final List<int> idKeranjang;
  final double total;

  const CheckoutScreen(
      {super.key, required this.idKeranjang, required this.total});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _nama = TextEditingController();
  final _kontak = TextEditingController();
  final _alamat = TextEditingController();
  final _catatan = TextEditingController();
  String _pengiriman = 'JNT Cargo';
  bool _loading = false;
  bool _memuatProduk = true;
  List _produk = [];
  Map<String, dynamic>? _sesi;

  final Map<String, String> _opsiPengiriman = {
    'JNT Cargo': 'Estimasi 3-5 hari kerja',
    'Company Delivery': 'Diantar armada Elite Sigmatech',
    'Pickup': 'Ambil di gudang perusahaan',
  };

  @override
  void initState() {
    super.initState();
    _isiDataDiri();
    _muatProduk();
  }

  @override
  void dispose() {
    _nama.dispose();
    _kontak.dispose();
    _alamat.dispose();
    _catatan.dispose();
    super.dispose();
  }

  Future<void> _isiDataDiri() async {
    final sesi = await api.ambilSesi();
    if (sesi != null && mounted) {
      setState(() {
        _sesi = sesi;
        _nama.text = sesi['nama'] ?? '';
        _kontak.text = sesi['no_telepon'] ?? '';
        _alamat.text = sesi['alamat'] ?? '';
      });
    }
  }

  // Mengambil rincian item hanya untuk ditampilkan; data pesanan tetap
  // dikirim lewat id_keranjang ke pesanan.php.
  Future<void> _muatProduk() async {
    final sesi = await api.ambilSesi();
    if (sesi == null) {
      if (mounted) setState(() => _memuatProduk = false);
      return;
    }
    final res = await api.get(
        'keranjang.php?action=daftar&id_pelanggan=${keInt(sesi['id_pelanggan'])}');
    if (!mounted) return;
    if (res['sukses'] == true) {
      final semua = keList(res['keranjang']);
      final ids = widget.idKeranjang.toSet();
      setState(() {
        _produk = semua
            .where((k) => ids.contains(keInt(k['id_keranjang'])))
            .toList();
        _memuatProduk = false;
      });
    } else {
      setState(() => _memuatProduk = false);
    }
  }

  Future<void> _buatPesanan() async {
    if (_nama.text.isEmpty || _kontak.text.isEmpty || _alamat.text.isEmpty) {
      _pesan('Nama penerima, kontak, dan alamat wajib diisi');
      return;
    }
    setState(() => _loading = true);
    final res = await api.post('pesanan.php?action=buat', {
      'id_pelanggan': keInt(_sesi!['id_pelanggan']),
      'nama_penerima': _nama.text.trim(),
      'kontak': _kontak.text.trim(),
      'alamat': _alamat.text.trim(),
      'metode_pengiriman': _pengiriman,
      'catatan': _catatan.text.trim(),
      'id_keranjang': widget.idKeranjang,
    });
    setState(() => _loading = false);
    if (!mounted) return;
    if (res['sukses'] == true) {
      Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (_) => MenungguPembayaranScreen(
                noPesanan: '${res['no_pesanan'] ?? ''}',
                total: keDouble(res['total']),
                batas: '${res['batas_pembayaran'] ?? ''}',
              )));
    } else {
      _pesan(res['pesan'] ?? 'Gagal membuat pesanan');
    }
  }

  void _pesan(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _ubahAlamat() async {
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheet) => Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(sheet).viewInsets.bottom),
        child: SheetPutih(
          judul: 'Alamat Pengiriman',
          anak: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const LabelField('Nama Penerima'),
                TextField(
                  controller: _nama,
                  textCapitalization: TextCapitalization.words,
                  decoration:
                      const InputDecoration(hintText: 'Nama lengkap penerima'),
                ),
                const SizedBox(height: 16),
                const LabelField('Nomor Telepon'),
                TextField(
                  controller: _kontak,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(hintText: '08xx xxxx xxxx'),
                ),
                const SizedBox(height: 16),
                const LabelField('Alamat Lengkap'),
                TextField(
                  controller: _alamat,
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                      hintText: 'Jalan, nomor, kota, kode pos'),
                ),
                const SizedBox(height: 22),
                TombolPil(
                  teks: 'Simpan Alamat',
                  tinggi: 52,
                  onTap: () => Navigator.of(sheet).pop(true),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.latar,
      appBar: const AppBarPutih(
        judul: 'Checkout',
        warnaJudul: AppColors.biru,
        tampilkanGaris: true,
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
            children: [
              _kartuAlamat(),
              const SizedBox(height: 14),
              _kartuProduk(),
              const SizedBox(height: 14),
              _kartuPengiriman(),
              const SizedBox(height: 14),
              _kartuPembayaran(),
              const SizedBox(height: 14),
              _kartuCatatan(),
              const SizedBox(height: 14),
              _kartuRingkasan(),
            ],
          ),
          const FabWa(bawah: 18),
        ],
      ),
      bottomNavigationBar: _barBawah(),
    );
  }

  // -------------------------------------------------------------- kerangka
  Widget _kartu({required List<Widget> anak}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.abuGaris),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: anak,
      ),
    );
  }

  Widget _kepala(IconData ikon, String judul, {Widget? aksi}) {
    return Row(
      children: [
        TileIkon(ikon: ikon),
        const SizedBox(width: 12),
        Expanded(
          child: Text(judul,
              style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.teksGelap)),
        ),
        if (aksi != null) aksi,
      ],
    );
  }

  // --------------------------------------------------------------- alamat
  Widget _kartuAlamat() {
    final adaNama = _nama.text.trim().isNotEmpty;
    final adaAlamat = _alamat.text.trim().isNotEmpty;
    return _kartu(anak: [
      _kepala(Icons.location_on_outlined, 'Alamat Pengiriman',
          aksi: GestureDetector(
            onTap: _ubahAlamat,
            behavior: HitTestBehavior.opaque,
            child: const Padding(
              padding: EdgeInsets.only(left: 8, top: 6, bottom: 6),
              child: Text('Ubah Alamat',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.biru)),
            ),
          )),
      const SizedBox(height: 14),
      const Divider(height: 1, color: AppColors.abuGaris),
      const SizedBox(height: 14),
      if (!adaNama && !adaAlamat)
        GestureDetector(
          onTap: _ubahAlamat,
          behavior: HitTestBehavior.opaque,
          child: const Text('Lengkapi nama, kontak, dan alamat pengiriman.',
              style: TextStyle(
                  fontSize: 14.5,
                  height: 1.55,
                  color: AppColors.teksAbu)),
        )
      else ...[
        if (adaNama)
          Text(_nama.text.trim(),
              style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.teksGelap)),
        if (adaAlamat) ...[
          const SizedBox(height: 6),
          Text(_alamat.text.trim(),
              style: const TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  color: AppColors.teksAbu)),
        ],
        if (_kontak.text.trim().isNotEmpty) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.phone_outlined,
                  size: 15, color: AppColors.teksAbu),
              const SizedBox(width: 6),
              Text(_kontak.text.trim(),
                  style: const TextStyle(
                      fontSize: 14, color: AppColors.teksAbu)),
            ],
          ),
        ],
      ],
    ]);
  }

  // --------------------------------------------------------------- produk
  Widget _kartuProduk() {
    return _kartu(anak: [
      _kepala(Icons.inventory_2_outlined, 'Produk Pesanan'),
      const SizedBox(height: 6),
      if (_memuatProduk)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 18),
          child: Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        )
      else if (_produk.isEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Row(
            children: [
              Expanded(
                child: Text('${widget.idKeranjang.length} produk dipilih',
                    style: const TextStyle(
                        fontSize: 14.5, color: AppColors.teksAbu)),
              ),
              Text(formatRupiah(widget.total),
                  style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.teksGelap)),
            ],
          ),
        )
      else
        ..._produk.map<Widget>((k) => _barisProduk(k)).toList(),
    ]);
  }

  Widget _barisProduk(dynamic k) {
    final gambar = '${k['gambar'] ?? ''}';
    final url = gambar.isEmpty
        ? ''
        : '${ApiService.baseUrl}/uploads.php?file=produk/$gambar';
    final jumlah = keInt(k['jumlah']);
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 68,
              height: 68,
              child: GambarProduk(url: url, ikon: Icons.view_in_ar_outlined),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${k['nama_produk'] ?? ''}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 15.5,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                        color: AppColors.teksGelap)),
                const SizedBox(height: 4),
                Text('${k['nama_subkategori'] ?? ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.teksAbu)),
                const SizedBox(height: 2),
                Text('$jumlah pcs · ${formatRupiah(keDouble(k['harga']))}',
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.teksAbu)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(formatRupiah(keDouble(k['subtotal'])),
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.teksGelap)),
        ],
      ),
    );
  }

  // ----------------------------------------------------------- pengiriman
  Widget _kartuPengiriman() {
    return _kartu(anak: [
      _kepala(Icons.local_shipping_outlined, 'Metode Pengiriman'),
      const SizedBox(height: 14),
      ..._opsiPengiriman.entries.map<Widget>((e) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _kotakPilihan(
              judul: e.key,
              sub: e.value,
              aktif: _pengiriman == e.key,
              onTap: () => setState(() => _pengiriman = e.key),
            ),
          )),
    ]);
  }

  Widget _kartuPembayaran() {
    return _kartu(anak: [
      _kepala(Icons.credit_card, 'Metode Pembayaran'),
      const SizedBox(height: 14),
      _kotakPilihan(
        judul: 'Bank Transfer',
        sub: 'Bank BCA',
        aktif: true,
        onTap: () {},
      ),
    ]);
  }

  Widget _kotakPilihan({
    required String judul,
    required String sub,
    required bool aktif,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: aktif ? AppColors.biru : AppColors.abuBatas,
              width: aktif ? 2 : 1),
        ),
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: aktif ? AppColors.biru : Colors.white,
                border: Border.all(
                    color:
                        aktif ? AppColors.biru : const Color(0xFFCBD5E1),
                    width: 1.6),
              ),
              child: aktif
                  ? Center(
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                            color: Colors.white, shape: BoxShape.circle),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(judul,
                      style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.teksGelap)),
                  const SizedBox(height: 2),
                  Text(sub,
                      style: const TextStyle(
                          fontSize: 13, color: AppColors.teksAbu)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------- catatan
  Widget _kartuCatatan() {
    return _kartu(anak: [
      _kepala(Icons.edit_note, 'Catatan Pesanan'),
      const SizedBox(height: 12),
      TextField(
        controller: _catatan,
        maxLines: 2,
        textCapitalization: TextCapitalization.sentences,
        decoration:
            const InputDecoration(hintText: 'Opsional, mis. jam pengiriman'),
      ),
    ]);
  }

  // ------------------------------------------------------------- ringkasan
  Widget _kartuRingkasan() {
    return _kartu(anak: [
      const Text('Ringkasan Pembayaran',
          style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.teksGelap)),
      const SizedBox(height: 14),
      BarisInfo(
        label: 'Subtotal',
        nilai: NilaiInfo(formatRupiah(widget.total), ukuran: 14),
      ),
      const SizedBox(height: 10),
      const PemisahTitik(),
      const SizedBox(height: 14),
      Row(
        children: [
          const Expanded(
            child: Text('Total',
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.teksGelap)),
          ),
          Text(formatRupiah(widget.total),
              style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.biru)),
        ],
      ),
    ]);
  }

  Widget _barBawah() {
    return BarBawah(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      anak: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Total Pembayaran',
                    style:
                        TextStyle(fontSize: 13, color: AppColors.teksAbu)),
              ),
              Text(formatRupiah(widget.total),
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.teksGelap)),
            ],
          ),
          const SizedBox(height: 10),
          TombolPil(
            teks: 'Buat Pesanan',
            tinggi: 52,
            radius: 14,
            memuat: _loading,
            onTap: _buatPesanan,
            ikon:
                const Icon(Icons.arrow_forward, size: 18, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
