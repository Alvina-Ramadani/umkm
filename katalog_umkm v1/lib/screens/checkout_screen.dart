import 'package:flutter/material.dart';
import '../models/app_state.dart';
import '../models/produk.dart';
import 'qris_payment_screen.dart';
import 'transfer_payment_screen.dart';
import 'order_status_screen.dart';
import 'chat_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final List<PesananItem> items;
  final int subtotal;
  final String namaUser;
  final String noWaUser;

  const CheckoutScreen({
    super.key,
    required this.items,
    required this.subtotal,
    this.namaUser = 'Pelanggan',
    this.noWaUser = '-',
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const Color _hijau = Color(0xFF2E7D32);
  static const Color _hijauBg = Color(0xFFF1F8E9);
  static const Color _hijauMuda = Color(0xFFE8F5E9);

  final _voucherController = TextEditingController();

  String _metodePengiriman = 'Diambil Ojol (Pesan Sendiri)';
  String _metodePembayaran = 'QRIS';

  int _diskonVoucher = 0;
  String? _voucherAktif;
  String? _pesanVoucher;

  @override
  void dispose() {
    _voucherController.dispose();
    super.dispose();
  }

  // Ambil angka minimal belanja dari syarat voucher (misal: "Minimal belanja Rp 25.000" -> 25000)
  int _ekstrakMinimalBelanja(VoucherItem voucher) {
    final lower = voucher.syarat.toLowerCase();
    if (!lower.contains('minimal') && !lower.contains('min')) return 0;
    final regex = RegExp(r'rp\s*([\d.]+)', caseSensitive: false);
    final match = regex.firstMatch(voucher.syarat);
    if (match != null) {
      final angkaStr = match.group(1)!.replaceAll('.', '');
      return int.tryParse(angkaStr) ?? 0;
    }
    return 0;
  }

  void _pakaiVoucher() {
    final kode = _voucherController.text.trim().toUpperCase();
    if (kode.isEmpty) {
      setState(() {
        _diskonVoucher = 0;
        _voucherAktif = null;
        _pesanVoucher = 'Masukkan kode voucher terlebih dahulu.';
      });
      return;
    }

    final cocok = AppState.voucherTersedia
        .where((v) => v.kode.toUpperCase() == kode)
        .toList();

    if (cocok.isEmpty) {
      setState(() {
        _diskonVoucher = 0;
        _voucherAktif = null;
        _pesanVoucher =
            'Kode voucher tidak valid atau sedang dinonaktifkan admin.';
      });
      return;
    }

    final voucher = cocok.first;
    final minBelanja = _ekstrakMinimalBelanja(voucher);

    if (widget.subtotal < minBelanja) {
      setState(() {
        _diskonVoucher = 0;
        _voucherAktif = null;
        _pesanVoucher =
            'Minimal belanja ${formatRupiah(minBelanja)} untuk memakai ${voucher.kode}.';
      });
      return;
    }

    setState(() {
      _voucherAktif = voucher.kode;
      _diskonVoucher = voucher.potongan > widget.subtotal
          ? widget.subtotal
          : voucher.potongan;
      _pesanVoucher = voucher.potongan > 0
          ? 'Voucher ${voucher.kode} berhasil dipakai (-${formatRupiah(_diskonVoucher)})'
          : 'Voucher ${voucher.kode} berhasil dipakai (${voucher.judul})';
    });
  }

  void _konfirmasiPesanan() {
    final int totalAkhir = widget.subtotal - _diskonVoucher;

    final List<PesananItem> itemsFinal = widget.items.map((item) {
      return PesananItem(
        namaProduk: item.namaProduk,
        jumlah: item.jumlah,
        hargaSatuan: item.hargaSatuan,
        catatan: [
          if (item.catatan != null && item.catatan!.isNotEmpty) item.catatan!,
          'Bayar: $_metodePembayaran',
          'Pengambilan: $_metodePengiriman',
          if (_voucherAktif != null) 'Voucher: $_voucherAktif',
        ].join(' | '),
      );
    }).toList();

    if (_metodePembayaran == 'QRIS') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => QrisPaymentScreen(
            items: itemsFinal,
            totalHarga: totalAkhir,
            namaUser: widget.namaUser,
            noWaUser: widget.noWaUser,
          ),
        ),
      );
      return;
    }

    if (_metodePembayaran == 'Transfer Bank') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => TransferPaymentScreen(
            items: itemsFinal,
            totalHarga: totalAkhir,
            namaUser: widget.namaUser,
            noWaUser: widget.noWaUser,
          ),
        ),
      );
      return;
    }

    // COD: simpan pesanan & langsung buka halaman Status Pesanan
    AppState.tambahPesananBaru(
      namaPelanggan: widget.namaUser,
      noWa: widget.noWaUser,
      items: itemsFinal,
      totalHarga: totalAkhir,
      metodeBayar: _metodePembayaran,
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => OrderStatusScreen(
          items: itemsFinal,
          totalHarga: totalAkhir,
          namaUser: widget.namaUser,
          metodePembayaran: _metodePembayaran,
          metodePengiriman: _metodePengiriman,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int totalAkhir = widget.subtotal - _diskonVoucher;
    final voucherAktifList = AppState.voucherTersedia;

    return Scaffold(
      backgroundColor: _hijauBg,
      appBar: AppBar(
        title: const Text('Konfirmasi Pesanan'),
        backgroundColor: _hijau,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCard(
              title: 'Ringkasan Menu',
              icon: Icons.receipt_long,
              child: Column(
                children: widget.items.map((item) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${item.jumlah}x ${item.namaProduk}${item.catatan != null ? ' (${item.catatan})' : ''}',
                            style: const TextStyle(fontSize: 13.5),
                          ),
                        ),
                        Text(
                          formatRupiah(item.hargaSatuan * item.jumlah),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),

            // Bagian Metode Pengambilan (Revisi sesuai Mockup)
            _buildCard(
              title: 'Metode Pengambilan',
              icon: Icons.storefront_outlined,
              child: Column(
                children: [
                  _buildOpsiPengambilan(
                    nilai: 'Ambil Sendiri di Warung (Gratis)',
                    judul: 'Ambil Sendiri di Warung (Gratis)',
                    deskripsi:
                        'Ambil langsung ke Warung Pojok setelah status "Selesai".',
                  ),
                  if (!_metodePembayaran.startsWith('COD')) ...[
                    const SizedBox(height: 10),
                    _buildOpsiPengambilan(
                      nilai: 'Diambil Ojol (Pesan Sendiri)',
                      judul: 'Diambil Ojol (Pesan Sendiri)',
                      deskripsi:
                          'Pesan Gojek/Grab saat status "Sedang Dibuat", lalu isi data driver.',
                      badge: 'Direkomendasikan',
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),

            _buildCard(
              title: 'Voucher / Promo',
              icon: Icons.confirmation_number_outlined,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _voucherController,
                          textCapitalization: TextCapitalization.characters,
                          decoration: InputDecoration(
                            hintText: 'Masukkan kode voucher',
                            filled: true,
                            fillColor: _hijauBg,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _hijau,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: _pakaiVoucher,
                        child: const Text('Pakai'),
                      ),
                    ],
                  ),
                  if (_pesanVoucher != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _pesanVoucher!,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _voucherAktif != null ? _hijau : Colors.red,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  if (voucherAktifList.isEmpty)
                    const Text(
                      'Tidak ada voucher promo yang tersedia saat ini.',
                      style: TextStyle(fontSize: 11.5, color: Colors.black54),
                    )
                  else
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: voucherAktifList.map((v) {
                        return ActionChip(
                          backgroundColor: _hijauMuda,
                          side: const BorderSide(color: Color(0xFFA5D6A7)),
                          label: Text(
                            '${v.kode} (${v.judul})',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: _hijau,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          onPressed: () {
                            _voucherController.text = v.kode;
                            _pakaiVoucher();
                          },
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildCard(
              title: 'Metode Pembayaran',
              icon: Icons.payments_outlined,
              child: Column(
                children: [
                  _buildOpsiBayar(
                    'QRIS',
                    'Scan & upload bukti bayar',
                    Icons.qr_code_2,
                  ),
                  _buildOpsiBayar(
                    'COD (Bayar di Tempat)',
                    'Bayar tunai saat mengambil di warung',
                    Icons.money,
                  ),
                  _buildOpsiBayar(
                    'Transfer Bank',
                    'BCA / BRI / Mandiri',
                    Icons.account_balance,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildCard(
              title: 'Rincian Pembayaran',
              icon: Icons.summarize_outlined,
              child: Column(
                children: [
                  _buildBarisHarga('Subtotal', formatRupiah(widget.subtotal)),
                  if (_diskonVoucher > 0)
                    _buildBarisHarga(
                      'Diskon Voucher ($_voucherAktif)',
                      '-${formatRupiah(_diskonVoucher)}',
                      warnaNilai: Colors.red,
                    ),
                  const Divider(height: 18),
                  _buildBarisHarga(
                    'Total Bayar',
                    formatRupiah(totalAkhir),
                    isBold: true,
                    warnaNilai: _hijau,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: _hijau,
                  side: const BorderSide(color: _hijau, width: 1.4),
                  backgroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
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
                icon: const Icon(Icons.chat_outlined),
                label: const Text(
                  'Chat Penjual',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Total Bayar', style: TextStyle(fontSize: 12)),
                Text(
                  formatRupiah(totalAkhir),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _hijau,
                  ),
                ),
              ],
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _hijau,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: _konfirmasiPesanan,
              child: const Text(
                'Konfirmasi & Pesan',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOpsiPengambilan({
    required String nilai,
    required String judul,
    required String deskripsi,
    String? badge,
  }) {
    final bool dipilih = _metodePengiriman == nilai;

    return InkWell(
      onTap: () => setState(() => _metodePengiriman = nilai),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: dipilih ? _hijauMuda : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: dipilih ? _hijau : const Color(0xFFD1D5DB),
            width: dipilih ? 1.5 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: dipilih ? _hijau : Colors.transparent,
                  border: Border.all(
                    color: dipilih ? _hijau : const Color(0xFF9CA3AF),
                    width: 1.5,
                  ),
                ),
                child: dipilih
                    ? const Icon(Icons.check, size: 14, color: Colors.white)
                    : null,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        judul,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                      if (badge != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: _hijau,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            badge,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    deskripsi,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF4B5563),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard({
    required String title,
    required IconData icon,
    required Widget child,
    Widget? trailing,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFC8E6C9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: _hijau),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14.5,
                  ),
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _buildOpsiBayar(String nama, String sub, IconData icon) {
    final bool dipilih = _metodePembayaran == nama;
    return InkWell(
      onTap: () => setState(() {
        _metodePembayaran = nama;
        if (nama.startsWith('COD')) {
          _metodePengiriman = 'Ambil Sendiri di Warung (Gratis)';
        }
      }),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: dipilih ? _hijauMuda : _hijauBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: dipilih ? _hijau : Colors.transparent,
            width: 1.3,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: _hijau, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nama,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                  Text(
                    sub,
                    style: const TextStyle(fontSize: 11, color: Colors.black54),
                  ),
                ],
              ),
            ),
            Icon(
              dipilih ? Icons.radio_button_checked : Icons.radio_button_off,
              color: _hijau,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBarisHarga(
    String label,
    String nilai, {
    bool isBold = false,
    Color? warnaNilai,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: isBold ? 15 : 13.5,
            ),
          ),
          Text(
            nilai,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              fontSize: isBold ? 15 : 13.5,
              color: warnaNilai ?? Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}