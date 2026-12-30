import 'package:flutter/material.dart';
import '../models/app_state.dart';
import '../models/produk.dart';
import 'order_status_screen.dart';

class MyOrdersScreen extends StatefulWidget {
  final String namaUser;
  final Function(Pesanan) onPesanLagi;

  const MyOrdersScreen({
    super.key,
    required this.namaUser,
    required this.onPesanLagi,
  });

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  static const Color _hijau = Color(0xFF2E7D32);
  static const Color _hijauBg = Color(0xFFF1F8E9);

  @override
  void initState() {
    super.initState();
    AppState.muatPesananDariFirestore().then((_) {
      if (mounted) setState(() {});
    });
  }

  // Cari path foto berdasarkan nama produk di katalog
  String? _cariFotoProduk(String namaProduk) {
    final cocok = daftarProduk.where(
      (p) => p.nama.toLowerCase() == namaProduk.toLowerCase(),
    );
    if (cocok.isNotEmpty) return cocok.first.imagePath;
    return null;
  }

  Widget _buildFotoItem(String namaProduk) {
    final path = _cariFotoProduk(namaProduk);
    const placeholder = ColoredBox(
      color: Color(0xFFE8F5E9),
      child: Icon(Icons.fastfood_rounded, color: _hijau, size: 24),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: 52,
        height: 52,
        child: (path != null && path.isNotEmpty)
            ? Image.asset(
                path,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => placeholder,
              )
            : placeholder,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pesananSaya = AppState.pesananPembeliAktif;

    final pesananBerjalan = pesananSaya
        .where((p) => p.status != 'Selesai' && p.status != 'Dibatalkan')
        .toList();

    final pesananRiwayat = pesananSaya
        .where((p) => p.status == 'Selesai' || p.status == 'Dibatalkan')
        .toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: _hijauBg,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            color: Colors.white,
            child: TabBar(
              labelColor: _hijau,
              unselectedLabelColor: Colors.grey,
              indicatorColor: _hijau,
              indicatorWeight: 3,
              tabs: [
                Tab(text: 'Berjalan (${pesananBerjalan.length})'),
                Tab(text: 'Riwayat (${pesananRiwayat.length})'),
              ],
            ),
          ),
        ),
        body: TabBarView(
          children: [
            _buildListPesanan(pesananBerjalan, isRiwayat: false),
            _buildListPesanan(pesananRiwayat, isRiwayat: true),
          ],
        ),
      ),
    );
  }

  Widget _buildListPesanan(List<Pesanan> list, {required bool isRiwayat}) {
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isRiwayat ? Icons.history : Icons.receipt_long_outlined,
              size: 56,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 12),
            Text(
              isRiwayat
                  ? 'Belum ada riwayat pesanan.'
                  : 'Tidak ada pesanan yang sedang berjalan.',
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(14),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final pesanan = list[index];
        return _buildKartuPesanan(pesanan, isRiwayat: isRiwayat);
      },
    );
  }

  Widget _buildKartuPesanan(Pesanan pesanan, {required bool isRiwayat}) {
    final Color warnaStatus = pesanan.status == 'Selesai'
        ? _hijau
        : (pesanan.status == 'Dibatalkan'
            ? Colors.red
            : Colors.orange.shade800);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFC8E6C9)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: ID Pesanan & Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${pesanan.id} • ${pesanan.waktu}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13.5,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: warnaStatus.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  pesanan.status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: warnaStatus,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 18),

          // Daftar Item dengan Foto
          ...pesanan.items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildFotoItem(item.namaProduk),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.namaProduk,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${item.jumlah}x ${formatRupiah(item.hargaSatuan)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        if (item.catatan != null && item.catatan!.isNotEmpty)
                          Text(
                            item.catatan!,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.black54,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  Text(
                    formatRupiah(item.hargaSatuan * item.jumlah),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 18),

          // Footer: Total Harga & Tombol Aksi
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total Pembayaran',
                    style: TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                  Text(
                    formatRupiah(pesanan.totalHarga),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: _hijau,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  if (!isRiwayat)
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _hijau,
                        side: const BorderSide(color: _hijau),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => OrderStatusScreen(
                              items: pesanan.items,
                              totalHarga: pesanan.totalHarga,
                              namaUser: pesanan.namaPelanggan,
                              metodePembayaran: pesanan.metodeBayar,
                            ),
                          ),
                        ).then((_) => setState(() {}));
                      },
                      child: const Text(
                        'Lihat Status',
                        style: TextStyle(fontSize: 12),
                      ),
                    )
                  else
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _hijau,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      onPressed: () => widget.onPesanLagi(pesanan),
                      icon: const Icon(Icons.replay, size: 16),
                      label: const Text(
                        'Pesan Lagi',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}