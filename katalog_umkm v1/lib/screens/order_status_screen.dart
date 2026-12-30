import 'package:flutter/material.dart';
import '../models/produk.dart';
import '../models/app_state.dart';
import 'chat_screen.dart';

class OrderStatusScreen extends StatefulWidget {
  final List<PesananItem> items;
  final int totalHarga;
  final String namaUser;
  final String metodePembayaran;
  final String metodePengiriman;

  const OrderStatusScreen({
    super.key,
    required this.items,
    required this.totalHarga,
    this.namaUser = 'Pelanggan',
    this.metodePembayaran = 'COD (Bayar di Tempat)',
    this.metodePengiriman = 'Diambil Ojol (Pesan Sendiri)',
  });

  @override
  State<OrderStatusScreen> createState() => _OrderStatusScreenState();
}

class _OrderStatusScreenState extends State<OrderStatusScreen> {
  static const Color _hijau = Color(0xFF2E7D32);
  static const Color _hijauTua = Color(0xFF1B5E20);
  static const Color _hijauBg = Color(0xFFF1F8E9);
  static const Color _hijauMuda = Color(0xFFE8F5E9);
  static const Color _hijauBorder = Color(0xFFC8E6C9);

  final TextEditingController _driverController = TextEditingController();
  final TextEditingController _platController = TextEditingController();

  // 0 = Pesanan Masuk, 1 = Sedang Dibuat, 2 = Selesai & Siap Diambil
  int _statusAktif = 1;
  String _idPesanan = '#WP-015';
  String _waktuPesanan = '13.15 WIB';
  bool get _ambilSendiri =>
    widget.metodePengiriman.startsWith('Ambil') ||
    widget.items.any((i) => (i.catatan ?? '').contains('Ambil Sendiri'));

  @override
  void initState() {
    super.initState();
    _sinkronkanPesananDariState(prefillDriver: true);
  }

  @override
  void dispose() {
    _driverController.dispose();
    _platController.dispose();
    super.dispose();
  }

  int _cariIndexPesanan() {
    for (int i = 0; i < AppState.daftarPesanan.length; i++) {
      final p = AppState.daftarPesanan[i];
      if (p.totalHarga == widget.totalHarga &&
          p.namaPelanggan.toLowerCase() == widget.namaUser.toLowerCase()) {
        return i;
      }
    }
    return -1;
  }

  void _sinkronkanPesananDariState({bool prefillDriver = false}) {
    final idx = _cariIndexPesanan();
    if (idx == -1) {
      final now = DateTime.now();
      final jam = now.hour.toString().padLeft(2, '0');
      final menit = now.minute.toString().padLeft(2, '0');
      _waktuPesanan = '$jam.$menit WIB';
      return;
    }

    final p = AppState.daftarPesanan[idx];
    _idPesanan = p.id;
    _waktuPesanan = p.waktu;

    if (p.status == 'Selesai') {
      _statusAktif = 2;
    } else if (p.status == 'Diproses Dapur') {
      _statusAktif = 1;
    } else if (p.status == 'Diterima') {
      _statusAktif = 0;
    } else {
      _statusAktif = 0;
    }

    if (prefillDriver) {
      if (p.infoKurir != null && p.infoKurir!.isNotEmpty) {
        _driverController.text =
            p.infoKurir!.replaceFirst('Diambil Ojol: ', '').trim();
      }
      if (p.platKurir != null && p.platKurir!.isNotEmpty) {
        _platController.text = p.platKurir!;
      }
    }
  }

  void _refreshStatus() {
    setState(() {
      _sinkronkanPesananDariState();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Status pesanan diperbarui.'),
        backgroundColor: _hijau,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _simpanInfoDriver() {
    final driver = _driverController.text.trim();
    final plat = _platController.text.trim().toUpperCase();

    if (driver.isEmpty || plat.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lengkapi Layanan & Nama Driver serta Plat Nomor.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final idx = _cariIndexPesanan();
    if (idx != -1) {
      final p = AppState.daftarPesanan[idx];
      AppState.daftarPesanan[idx] = Pesanan(
        id: p.id,
        namaPelanggan: p.namaPelanggan,
        noWa: p.noWa,
        waktu: p.waktu,
        items: p.items,
        totalHarga: p.totalHarga,
        metodeBayar: p.metodeBayar,
        kodeRefQris: p.kodeRefQris,
        buktiQrisTersedia: p.buktiQrisTersedia,
        infoKurir: 'Diambil Ojol: $driver',
        platKurir: plat,
        catatanKurir: 'Kurir Pesanan Mandiri oleh Pembeli',
        bankSumber: p.bankSumber,
        waktuBayar: p.waktuBayar,
        status: p.status,
      );
    }

    FocusScope.of(context).unfocus();
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Info driver ($driver • $plat) terkirim ke dapur!'),
        backgroundColor: _hijau,
      ),
    );
  }

  String get _labelStatusBadge {
    if (_statusAktif == 2) return 'Selesai & Siap Diambil';
    if (_statusAktif == 1) return 'Sedang Dibuat';
    return 'Pesanan Masuk';
  }

  @override
  Widget build(BuildContext context) {
    final bool sudahSelesai = _statusAktif == 2;

    return Scaffold(
      backgroundColor: _hijauBg,
      appBar: AppBar(
        backgroundColor: _hijau,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              Navigator.of(context).popUntil((route) => route.isFirst);
            }
          },
          icon: const Icon(Icons.chevron_left_rounded, size: 28),
        ),
        title: Text(
          'Status Pesanan $_idPesanan',
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 17,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChatScreen(
                    namaUser: widget.namaUser,
                    role: 'pelanggan',
                  ),
                ),
              );
            },
            icon: const Icon(Icons.chat_bubble_outline_rounded, size: 20),
            tooltip: 'Chat Penjual',
          ),
          IconButton(
            onPressed: _refreshStatus,
            icon: const Icon(Icons.refresh_rounded, size: 22),
            tooltip: 'Perbarui Status',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Kartu Ringkasan Pesanan
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _hijauBorder),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0A000000),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pesanan $_idPesanan',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15.5,
                                color: Color(0xFF1F2937),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Tanggal: Hari ini, $_waktuPesanan',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: sudahSelesai
                              ? _hijauMuda
                              : const Color(0xFFFFF3E0),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _labelStatusBadge,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: sudahSelesai
                                ? _hijauTua
                                : const Color(0xFFB45309),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 22, color: Color(0xFFE5E7EB)),

                  // Daftar Item Pesanan
                  ...widget.items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${item.jumlah}x ${item.namaProduk}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                          if (item.catatan != null &&
                              item.catatan!.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              item.catatan!,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ],
                          if (item.rincianItem != null &&
                              item.rincianItem!.isNotEmpty)
                            ...item.rincianItem!.map(
                              (r) => Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  r,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF6B7280),
                                  ),
                                ),
                              ),
                            ),
                          if (sudahSelesai) ...[
                            const SizedBox(height: 6),
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 6,
                              children: [
                                Text(
                                  item.rating > 0
                                      ? 'Rating kamu (${item.rating}/5):'
                                      : 'Beri nilai menu:',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.black54,
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: List.generate(5, (index) {
                                    final starValue = index + 1;
                                    final isFilled = starValue <= item.rating;
                                    return GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          item.rating = starValue;
                                        });
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Terima kasih! Kamu memberi $starValue bintang untuk ${item.namaProduk}.',
                                            ),
                                            backgroundColor: _hijau,
                                            duration:
                                                const Duration(seconds: 2),
                                          ),
                                        );
                                      },
                                      child: Padding(
                                        padding:
                                            const EdgeInsets.only(right: 2),
                                        child: Icon(
                                          isFilled
                                              ? Icons.star_rounded
                                              : Icons.star_border_rounded,
                                          color: isFilled
                                              ? Colors.amber
                                              : Colors.grey.shade400,
                                          size: 22,
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 2),
                  Text(
                    formatRupiah(widget.totalHarga),
                    style: const TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: _hijau,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '(${widget.metodePembayaran})',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Bagian Lacak Pesanan (3 Tahap sesuai Mockup)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 2),
              child: Text(
                'Lacak Pesanan',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1F2937),
                ),
              ),
            ),
            const SizedBox(height: 12),

            _buildStepLacak(
              judul: 'Pesanan Masuk',
              deskripsi: 'Pesanan diterima & dikonfirmasi oleh Warung Pojok',
              waktuKanan: _waktuPesanan,
              ikon: Icons.check_rounded,
              isCompleted: _statusAktif >= 0,
              isCurrent: _statusAktif == 0,
              isLast: false,
              lineActive: _statusAktif >= 1,
            ),
            _buildStepLacak(
              judul: 'Sedang Dibuat',
              deskripsi:
                  'Dapur sedang memasak! Kamu sudah bisa pesan Gojek/Grab sekarang agar driver bisa langsung ambil.',
              ikon: Icons.soup_kitchen_outlined,
              isCompleted: _statusAktif >= 1,
              isCurrent: _statusAktif == 1,
              badgeAktif: _statusAktif == 1 ? 'Sedang Berjalan' : null,
              isLast: false,
              lineActive: _statusAktif >= 2,
            ),
            _buildStepLacak(
              judul: 'Selesai & Siap Diambil',
              deskripsi:
                  'Makanan siap diambil di warung atau dijemput driver Ojol',
              ikon: Icons.storefront_outlined,
              isCompleted: _statusAktif >= 2,
              isCurrent: _statusAktif == 2,
              badgeAktif: _statusAktif == 2 ? 'Siap Diambil' : null,
              isLast: true,
              lineActive: false,
            ),

            const SizedBox(height: 18),

            // Kartu Input Info Driver Ojol (sesuai Mockup)
            if (!_ambilSendiri && _statusAktif == 1)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _hijauBorder),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0D000000),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.two_wheeler_rounded, color: _hijau, size: 20),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Input Info Driver Ojol (Bisa diisi sekarang)',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Jika memesan ojol, isi data driver agar Ibu Warung tahu siapa yang mengambil makananmu saat sudah matang.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF4B5563),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Layanan & Nama Driver',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _driverController,
                    decoration: InputDecoration(
                      hintText: 'Gojek - Budi',
                      hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
                      filled: true,
                      fillColor: const Color(0xFFF9FAFB),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(9),
                        borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(9),
                        borderSide: const BorderSide(color: _hijau, width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Plat Nomor',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _platController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      hintText: 'B 1234 XYZ',
                      hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
                      filled: true,
                      fillColor: const Color(0xFFF9FAFB),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(9),
                        borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(9),
                        borderSide: const BorderSide(color: _hijau, width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 45,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _hijau,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: _simpanInfoDriver,
                      icon: const Icon(Icons.save_outlined, size: 18),
                      label: const Text(
                        'Simpan & Kirim ke Dapur',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Lokasi Warung & Tombol Kembali ke Beranda
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.location_on, size: 16, color: _hijau),
                SizedBox(width: 4),
                Flexible(
                  child: Text(
                    'Lokasi Warung: Jl. Raya Pojok No. 12 (Samping Pos)',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF374151),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 46,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: _hijau,
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: _hijauBorder, width: 1.3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () =>
                    Navigator.of(context).popUntil((route) => route.isFirst),
                child: const Text(
                  'Kembali ke Beranda',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepLacak({
    required String judul,
    required String deskripsi,
    required IconData ikon,
    required bool isCompleted,
    required bool isCurrent,
    required bool isLast,
    required bool lineActive,
    String? waktuKanan,
    String? badgeAktif,
  }) {
    final Color circleBg = isCurrent
        ? _hijau
        : (isCompleted ? const Color(0xFF2E9E47) : const Color(0xFFE5E7EB));
    final Color iconColor =
        (isCurrent || isCompleted) ? Colors.white : const Color(0xFF9CA3AF);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: circleBg,
                shape: BoxShape.circle,
                boxShadow: isCurrent
                    ? [
                        BoxShadow(
                          color: _hijau.withOpacity(0.28),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                isCompleted && !isCurrent ? Icons.check_rounded : ikon,
                size: 18,
                color: iconColor,
              ),
            ),
            if (!isLast)
              Container(
                width: 2.2,
                height: 46,
                margin: const EdgeInsets.symmetric(vertical: 2),
                color: lineActive ? _hijau : const Color(0xFFD1D5DB),
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 2, bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            judul,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: isCurrent
                                  ? _hijau
                                  : (isCompleted
                                      ? const Color(0xFF1F2937)
                                      : const Color(0xFF6B7280)),
                            ),
                          ),
                          if (badgeAktif != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2.5,
                              ),
                              decoration: BoxDecoration(
                                color: _hijauMuda,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                badgeAktif,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: _hijauTua,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (waktuKanan != null)
                      Text(
                        waktuKanan,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  deskripsi,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.35,
                    color: (isCurrent || isCompleted)
                        ? const Color(0xFF4B5563)
                        : const Color(0xFF9CA3AF),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}