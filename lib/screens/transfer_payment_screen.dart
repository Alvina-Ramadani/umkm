import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../models/app_state.dart';
import '../models/produk.dart';
import 'order_status_screen.dart';

class _RekeningBank {
  final String namaBank;
  final String noRekening;
  final String atasNama;

  const _RekeningBank({
    required this.namaBank,
    required this.noRekening,
    required this.atasNama,
  });
}

class TransferPaymentScreen extends StatefulWidget {
  final List<PesananItem> items;
  final int totalHarga;
  final String namaUser;
  final String noWaUser;

  const TransferPaymentScreen({
    super.key,
    required this.items,
    required this.totalHarga,
    this.namaUser = 'Pelanggan',
    this.noWaUser = '-',
  });

  @override
  State<TransferPaymentScreen> createState() => _TransferPaymentScreenState();
}

class _TransferPaymentScreenState extends State<TransferPaymentScreen> {
  static const Color _hijau = Color(0xFF2E7D32);
  static const Color _hijauBg = Color(0xFFF1F8E9);
  static const Color _hijauMuda = Color(0xFFE8F5E9);

  // Ganti dengan nomor rekening Warung Pojok yang asli
  final List<_RekeningBank> _daftarBank = const [
    _RekeningBank(
      namaBank: 'BCA',
      noRekening: '1234567890',
      atasNama: 'Warung Pojok',
    ),
    _RekeningBank(
      namaBank: 'BRI',
      noRekening: '098765432101',
      atasNama: 'Warung Pojok',
    ),
    _RekeningBank(
      namaBank: 'Mandiri',
      noRekening: '1370012345678',
      atasNama: 'Warung Pojok',
    ),
  ];

  int _indexBankDipilih = 0;
  Uint8List? _buktiTransfer;

  Future<void> _pilihBuktiTransfer() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() => _buktiTransfer = bytes);
    }
  }

  void _salinTeks(String teks, String label) {
    Clipboard.setData(ClipboardData(text: teks));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label berhasil disalin!'),
        backgroundColor: _hijau,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _konfirmasiTransfer() {
    if (_buktiTransfer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan upload bukti transfer terlebih dahulu.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final bank = _daftarBank[_indexBankDipilih];

    final List<PesananItem> itemsDenganBank = widget.items.map((item) {
      return PesananItem(
        namaProduk: item.namaProduk,
        jumlah: item.jumlah,
        hargaSatuan: item.hargaSatuan,
        catatan: '${item.catatan ?? ''} | Bank: ${bank.namaBank}',
      );
    }).toList();

    AppState.tambahPesananBaru(
      namaPelanggan: widget.namaUser,
      noWa: widget.noWaUser,
      items: itemsDenganBank,
      totalHarga: widget.totalHarga,
      metodeBayar: 'Transfer Bank',
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Bukti transfer ${bank.namaBank} terkirim! Pesanan sedang diproses.',
        ),
        backgroundColor: _hijau,
      ),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => OrderStatusScreen(
          items: itemsDenganBank,
          totalHarga: widget.totalHarga,
          namaUser: widget.namaUser,
          metodePembayaran: 'Transfer Bank (${bank.namaBank})',
          metodePengiriman: 'Diantar',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bankAktif = _daftarBank[_indexBankDipilih];

    return Scaffold(
      backgroundColor: _hijauBg,
      appBar: AppBar(
        title: const Text('Pembayaran Transfer Bank'),
        backgroundColor: _hijau,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Total Pembayaran
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFC8E6C9)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total yang harus ditransfer',
                        style: TextStyle(fontSize: 12.5, color: Colors.black54),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formatRupiah(widget.totalHarga),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: _hijau,
                        ),
                      ),
                    ],
                  ),
                  TextButton.icon(
                    onPressed: () => _salinTeks(
                      widget.totalHarga.toString(),
                      'Nominal transfer',
                    ),
                    icon: const Icon(Icons.copy, size: 16, color: _hijau),
                    label: const Text(
                      'Salin',
                      style: TextStyle(color: _hijau),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 2. Pilih Bank Tujuan
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFC8E6C9)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pilih Bank Tujuan',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5),
                  ),
                  const SizedBox(height: 10),
                  for (int i = 0; i < _daftarBank.length; i++)
                    InkWell(
                      onTap: () => setState(() => _indexBankDipilih = i),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: _indexBankDipilih == i ? _hijauMuda : _hijauBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: _indexBankDipilih == i
                                ? _hijau
                                : Colors.transparent,
                            width: 1.3,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _indexBankDipilih == i
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_off,
                              color: _hijau,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Bank ${_daftarBank[i].namaBank}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '${_daftarBank[i].noRekening} • a.n ${_daftarBank[i].atasNama}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Salin nomor rekening',
                              icon: const Icon(
                                Icons.copy,
                                size: 18,
                                color: _hijau,
                              ),
                              onPressed: () => _salinTeks(
                                _daftarBank[i].noRekening,
                                'No. Rekening ${_daftarBank[i].namaBank}',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 3. Upload Bukti Transfer
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFC8E6C9)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Upload Bukti Transfer (${bankAktif.namaBank})',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (_buktiTransfer != null) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.memory(
                        _buktiTransfer!,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _hijau,
                        side: const BorderSide(color: _hijau, width: 1.2),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: _pilihBuktiTransfer,
                      icon: const Icon(Icons.upload_file),
                      label: Text(
                        _buktiTransfer == null
                            ? 'Pilih Foto Bukti Transfer'
                            : 'Ganti Foto Bukti Transfer',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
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
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: _hijau,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: _konfirmasiTransfer,
          child: const Text(
            'Kirim Bukti & Konfirmasi Pesanan',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
        ),
      ),
    );
  }
}