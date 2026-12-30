import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../models/app_state.dart';
import '../models/produk.dart';
import 'order_status_screen.dart';

class QrisPaymentScreen extends StatefulWidget {
  final List<PesananItem> items;
  final int totalHarga;
  final String namaUser;
  final String noWaUser;
  final String kodePesanan;

  const QrisPaymentScreen({
    super.key,
    required this.items,
    required this.totalHarga,
    this.namaUser = 'Pelanggan',
    this.noWaUser = '-',
    this.kodePesanan = 'WP-015',
  });

  @override
  State<QrisPaymentScreen> createState() => _QrisPaymentScreenState();
}

class _QrisPaymentScreenState extends State<QrisPaymentScreen> {
  static const Color _hijau = Color(0xFF2E7D32);
  static const Color _hijauTua = Color(0xFF1B5E20);
  static const Color _hijauBanner = Color(0xFFE8F5E9);
  static const Color _hijauBorder = Color(0xFFC8E6C9);
  static const Color _bgPage = Color(0xFFF1F8E9);
  static const Color _borderAbu = Color(0xFFE5E7EB);

  Uint8List? _buktiBayar;
  String _namaFileBukti = 'bukti_transfer.jpg';
  String _ukuranFileBukti = '';

  Future<void> _pilihBuktiBayar(ImageSource source) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: source,
      maxWidth: 1080,
      imageQuality: 80,
    );
    if (file != null) {
      final bytes = await file.readAsBytes();
      final sizeKb = (bytes.length / 1024).round();
      if (mounted) {
        setState(() {
          _buktiBayar = bytes;
          _namaFileBukti =
              file.name.isNotEmpty ? file.name : 'bukti_transfer.jpg';
          _ukuranFileBukti = '$sizeKb KB';
        });
      }
    }
  }

  void _salinNominal() {
    Clipboard.setData(ClipboardData(text: widget.totalHarga.toString()));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Nominal ${formatRupiah(widget.totalHarga)} berhasil disalin',
        ),
        backgroundColor: _hijau,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _downloadQris() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Simpan atau screenshot kode QRIS ini untuk scan dari galeri.',
        ),
        backgroundColor: _hijau,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _tampilkanBantuan() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text(
          'Cara Pembayaran QRIS',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          '1. Klik "Download QRIS" atau screenshot kode QRIS.\n'
          '2. Buka aplikasi GoPay / DANA / OVO / m-Banking.\n'
          '3. Pilih menu Scan QR lalu ambil gambar dari galeri.\n'
          '4. Masukkan nominal sesuai Total Bayar (klik "Salin Nominal").\n'
          '5. Upload screenshot bukti bayar lalu tekan "Kirim Bukti & Proses Pesanan".',
          style: TextStyle(fontSize: 13.5, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Mengerti',
              style: TextStyle(color: _hijau, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _tampilkanPilihanSumberFoto() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library, color: _hijau),
              title: const Text('Pilih dari Galeri'),
              onTap: () {
                Navigator.pop(ctx);
                _pilihBuktiBayar(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: _hijau),
              title: const Text('Ambil Foto Kamera'),
              onTap: () {
                Navigator.pop(ctx);
                _pilihBuktiBayar(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _kirimBuktiDanPesan() {
    if (_buktiBayar == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap upload bukti pembayaran QRIS terlebih dahulu!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    AppState.tambahPesananBaru(
      namaPelanggan: widget.namaUser,
      noWa: widget.noWaUser,
      items: widget.items,
      totalHarga: widget.totalHarga,
      metodeBayar: 'QRIS',
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Bukti QRIS terkirim! Pesanan menunggu verifikasi Pemilik.',
        ),
        backgroundColor: _hijau,
      ),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => OrderStatusScreen(
          items: widget.items,
          totalHarga: widget.totalHarga,
          namaUser: widget.namaUser,
          metodePembayaran: 'QRIS',
          metodePengiriman: 'Diantar',
        ),
      ),
    );
  }

  Widget _buildLogoQris() {
    return CustomPaint(
      painter: const _QrisLogoBracketPainter(),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        child: Text.rich(
          TextSpan(
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
              height: 1.05,
            ),
            children: [
              TextSpan(text: 'QR', style: TextStyle(color: Color(0xFF1D4E89))),
              TextSpan(text: 'I', style: TextStyle(color: Color(0xFFD32F2F))),
              TextSpan(text: 'S', style: TextStyle(color: Color(0xFF1D4E89))),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgPage,
      appBar: AppBar(
        backgroundColor: _hijau,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.chevron_left_rounded, size: 28),
        ),
        title: const Text(
          'Pembayaran QRIS',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            letterSpacing: 0.2,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _tampilkanBantuan,
            icon: const Icon(Icons.help_outline_rounded, size: 23),
            tooltip: 'Bantuan',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Banner Ringkasan Pesanan & Tombol Salin Nominal
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: const BoxDecoration(
                color: _hijauBanner,
                border: Border(
                  bottom: BorderSide(color: _hijauBorder, width: 1),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pesanan #${widget.kodePesanan}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: Color(0xFF555555),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Total Bayar: ${formatRupiah(widget.totalHarga)}',
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: _salinNominal,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _hijauTua,
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: _hijau, width: 1.1),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: const Icon(Icons.copy_outlined, size: 15),
                    label: const Text(
                      'Salin Nominal',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              child: Column(
                children: [
                  // Kartu QRIS Utama
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 20,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _borderAbu),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0D000000),
                          blurRadius: 10,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'SCAN QRIS UNTUK BAYAR',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 10),
                        _buildLogoQris(),
                        const SizedBox(height: 12),
                        const Text(
                          'WARUNG POJOK TANGERANG',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 14),
                        CustomPaint(
                          painter: const _QrCornerFramePainter(
                            color: Color(0xFF374151),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: SizedBox(
                              width: 195,
                              height: 195,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  const SizedBox.expand(
                                    child: CustomPaint(painter: _MockQrMatrixPainter()),
                                  ),
                                  Container(
                                    color: Colors.white,
                                    padding: const EdgeInsets.all(8),
                                    child: const Text(
                                      'QRIS CONTOH\nJANGAN DIBAYAR',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'NMID: ID1020304050607 • Warung Pojok',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF4B5563),
                          ),
                        ),
                        const SizedBox(height: 14),
                        OutlinedButton.icon(
                          onPressed: _downloadQris,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF1F2937),
                            backgroundColor: Colors.white,
                            side: const BorderSide(
                              color: Color(0xFFD1D5DB),
                              width: 1.1,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          icon: const Icon(
                            Icons.file_download_outlined,
                            size: 18,
                            color: Color(0xFF374151),
                          ),
                          label: const Text(
                            'Download QRIS',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Kartu Petunjuk Cara Bayar
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _borderAbu),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(top: 1),
                          child: Icon(
                            Icons.lightbulb_outline,
                            size: 18,
                            color: Color(0xFF4B5563),
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              style: TextStyle(
                                fontSize: 12.5,
                                color: Color(0xFF374151),
                                height: 1.4,
                              ),
                              children: [
                                TextSpan(
                                  text: 'Cara Bayar: ',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1F2937),
                                  ),
                                ),
                                TextSpan(
                                  text:
                                      'Download QRIS, buka GoPay / DANA / OVO / m-Banking, lalu scan dari galeri.',
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Kartu Upload Bukti Pembayaran (Screenshot)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _borderAbu),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Upload Bukti Pembayaran (Screenshot)',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 12),
                        InkWell(
                          onTap: _tampilkanPilihanSumberFoto,
                          borderRadius: BorderRadius.circular(10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // Thumbnail Preview / Placeholder
                              Container(
                                width: 64,
                                height: 74,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF3F4F6),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: const Color(0xFFD1D5DB),
                                  ),
                                ),
                                child: _buktiBayar != null
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(7),
                                        child: Image.memory(
                                          _buktiBayar!,
                                          fit: BoxFit.cover,
                                        ),
                                      )
                                    : const Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.receipt_long_outlined,
                                            size: 26,
                                            color: Color(0xFF6B7280),
                                          ),
                                          SizedBox(height: 2),
                                          Text(
                                            'Bukti',
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: Color(0xFF6B7280),
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: _buktiBayar != null
                                    ? Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: _hijauBanner,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: const Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.check,
                                                  size: 14,
                                                  color: _hijau,
                                                ),
                                                SizedBox(width: 4),
                                                Text(
                                                  'Bukti siap dikirim',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w700,
                                                    color: _hijau,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            '$_namaFileBukti ($_ukuranFileBukti)',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 12.5,
                                              color: Color(0xFF374151),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          const Text(
                                            'Ubah',
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              color: Color(0xFF4B5563),
                                              fontWeight: FontWeight.w600,
                                              decoration:
                                                  TextDecoration.underline,
                                            ),
                                          ),
                                        ],
                                      )
                                    : Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: _hijauBanner,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: const Text(
                                              'Belum ada bukti diunggah',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color: _hijauTua,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          const Text(
                                            'Pilih screenshot bukti transfer QRIS',
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              color: Color(0xFF4B5563),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          const Text(
                                            'Upload Bukti',
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              color: _hijau,
                                              fontWeight: FontWeight.w700,
                                              decoration:
                                                  TextDecoration.underline,
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: _borderAbu, width: 1)),
          ),
          child: SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: _hijau,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: _kirimBuktiDanPesan,
              icon: const Icon(Icons.file_upload_outlined, size: 20),
              label: const Text(
                'Kirim Bukti & Proses Pesanan',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QrisLogoBracketPainter extends CustomPainter {
  const _QrisLogoBracketPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF6B7280)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;

    const double len = 10;

    // Siku kiri atas
    canvas.drawPath(
      Path()
        ..moveTo(0, len)
        ..lineTo(0, 0)
        ..lineTo(len, 0),
      paint,
    );
    // Siku kanan bawah
    canvas.drawPath(
      Path()
        ..moveTo(size.width - len, size.height)
        ..lineTo(size.width, size.height)
        ..lineTo(size.width, size.height - len),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _QrCornerFramePainter extends CustomPainter {
  final Color color;

  const _QrCornerFramePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square;

    const double len = 24;

    // Kiri Atas
    canvas.drawPath(
      Path()
        ..moveTo(0, len)
        ..lineTo(0, 0)
        ..lineTo(len, 0),
      paint,
    );
    // Kanan Atas
    canvas.drawPath(
      Path()
        ..moveTo(size.width - len, 0)
        ..lineTo(size.width, 0)
        ..lineTo(size.width, len),
      paint,
    );
    // Kiri Bawah
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height - len)
        ..lineTo(0, size.height)
        ..lineTo(len, size.height),
      paint,
    );
    // Kanan Bawah
    canvas.drawPath(
      Path()
        ..moveTo(size.width - len, size.height)
        ..lineTo(size.width, size.height)
        ..lineTo(size.width, size.height - len),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MockQrMatrixPainter extends CustomPainter {
  const _MockQrMatrixPainter();

  void _drawFinder(Canvas canvas, double x, double y, double cell, Paint dark) {
    final white = Paint()..color = Colors.white;
    canvas.drawRect(Rect.fromLTWH(x, y, cell * 7, cell * 7), dark);
    canvas.drawRect(
      Rect.fromLTWH(x + cell, y + cell, cell * 5, cell * 5),
      white,
    );
    canvas.drawRect(
      Rect.fromLTWH(x + cell * 2, y + cell * 2, cell * 3, cell * 3),
      dark,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    const int n = 25;
    final double cell = size.width / n;
    final Paint dark = Paint()..color = const Color(0xFF111827);

    // 3 Kotak Finder sudut QR
    _drawFinder(canvas, 0, 0, cell, dark);
    _drawFinder(canvas, (n - 7) * cell, 0, cell, dark);
    _drawFinder(canvas, 0, (n - 7) * cell, cell, dark);

    // Modul data QR
    for (int r = 0; r < n; r++) {
      for (int c = 0; c < n; c++) {
        final inTopLeft = r < 8 && c < 8;
        final inTopRight = r < 8 && c >= n - 8;
        final inBottomLeft = r >= n - 8 && c < 8;
        if (inTopLeft || inTopRight || inBottomLeft) continue;

        final isDark =
            ((r * 17 + c * 31 + r * c) % 3 == 0) ||
            (((r * 7) ^ (c * 13)) % 5 == 0);
        if (isDark) {
          canvas.drawRect(
            Rect.fromLTWH(c * cell, r * cell, cell + 0.3, cell + 0.3),
            dark,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}