import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/app_state.dart';
import '../models/produk.dart';
import 'about_screen.dart';
import 'detail_screen.dart';
import 'login_screen.dart';

class AccountScreen extends StatefulWidget {
  final String namaUser;
  final String noWaUser;
  final Function(CartItem) onTambahKeranjang;

  const AccountScreen({
    super.key,
    required this.namaUser,
    required this.noWaUser,
    required this.onTambahKeranjang,
  });

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  static const Color _hijau = Color(0xFF2E7D32);
  static const Color _hijauBg = Color(0xFFF1F8E9);

  void _ubahAlamatDialog() {
    final controller = TextEditingController(text: AppState.alamatPembeli);
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Alamat Pengiriman'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Contoh: Jl. Maulana Yusuf No. 12, dekat minimarket...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _hijau,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              await AppState.simpanAlamatKeLokal(controller.text.trim());
              if (!mounted) return;
              setState(() {});
              if (dialogContext.mounted) Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Alamat berhasil disimpan!'),
                  backgroundColor: _hijau,
                ),
              );
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _tampilkanFavoritSheet() {
    final favorit =
        daftarProduk.where((p) => AppState.isFavorit(p.nama)).toList();

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Menu Favoritku (${favorit.length})',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              if (favorit.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      'Belum ada menu favorit.\nTap ikon hati pada menu yang kamu suka!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                )
              else
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: favorit.length,
                    itemBuilder: (context, index) {
                      final produk = favorit[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            produk.imagePath,
                            width: 48,
                            height: 48,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 48,
                              height: 48,
                              color: const Color(0xFFE8F5E9),
                              child: const Icon(Icons.fastfood_rounded,
                                  color: _hijau),
                            ),
                          ),
                        ),
                        title: Text(produk.nama,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(formatRupiah(produk.harga),
                            style: const TextStyle(color: _hijau)),
                        trailing: IconButton(
                          icon: const Icon(Icons.favorite,
                              color: Colors.redAccent),
                          onPressed: () async {
                            await AppState.toggleFavorit(produk.nama);
                            favorit.removeAt(index);
                            setModalState(() {});
                            setState(() {});
                          },
                        ),
                        onTap: () async {
                          Navigator.pop(context);
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DetailScreen(
                                produk: produk,
                                namaUser: widget.namaUser,
                                noWaUser: widget.noWaUser,
                              ),
                            ),
                          );
                          if (!mounted) return;
                          setState(() {});
                          if (result != null && result is CartItem) {
                            widget.onTambahKeranjang(result);
                          }
                        },
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _tampilkanVoucherSheet() {
    final voucherAktif = AppState.voucherTersedia;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Voucher Warjok Saya',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (voucherAktif.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'Belum ada voucher tersedia saat ini.\nPantau terus promo dari Warung Pojok ya!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              )
            else
              ...voucherAktif.map(
                (v) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFA5D6A7)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.confirmation_number,
                          color: _hijau, size: 30),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              v.judul,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: _hijau,
                              ),
                            ),
                            Text(
                              v.syarat,
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.black54),
                            ),
                            Text(
                              'Kode: ${v.kode}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: v.kode));
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content:
                                  Text('Kode "${v.kode}" berhasil disalin!'),
                              backgroundColor: _hijau,
                            ),
                          );
                        },
                        child: const Text(
                          'Salin',
                          style: TextStyle(
                              color: _hijau, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int jumlahFavorit =
        daftarProduk.where((p) => AppState.isFavorit(p.nama)).length;
    final int jumlahVoucher = AppState.voucherTersedia.length;

    return Scaffold(
      backgroundColor: _hijauBg,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Kartu Profil Pembeli
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _hijau,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, color: _hijau, size: 32),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.namaUser,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'WA: ${widget.noWaUser}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Menu Akun
          _buildMenuTile(
            icon: Icons.favorite,
            iconColor: Colors.redAccent,
            title: 'Menu Favorit',
            subtitle: '$jumlahFavorit menu yang kamu sukai',
            onTap: _tampilkanFavoritSheet,
          ),
          _buildMenuTile(
            icon: Icons.location_on,
            iconColor: _hijau,
            title: 'Alamat Pengiriman',
            subtitle: AppState.alamatPembeli.isEmpty
                ? 'Belum diatur — tap untuk menambahkan'
                : AppState.alamatPembeli,
            onTap: _ubahAlamatDialog,
          ),
          _buildMenuTile(
            icon: Icons.confirmation_number,
            iconColor: Colors.orange.shade700,
            title: 'Voucher Saya',
            subtitle: jumlahVoucher == 0
                ? 'Tidak ada voucher tersedia saat ini'
                : '$jumlahVoucher voucher promo tersedia',
            onTap: _tampilkanVoucherSheet,
          ),
          _buildMenuTile(
            icon: Icons.info_outline,
            iconColor: Colors.blueGrey,
            title: 'Tentang Warung Pojok',
            subtitle: 'Info lokasi, jam buka, & komitmen kami',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => Scaffold(
                  appBar: AppBar(title: const Text('Tentang Kami')),
                  body: const AboutScreen(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red.shade700,
              side: BorderSide(color: Colors.red.shade300),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const LoginScreen()),
            ),
            icon: const Icon(Icons.logout),
            label: const Text('Keluar Akun',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFC8E6C9)),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: iconColor.withOpacity(0.12),
          child: Icon(icon, color: iconColor, size: 22),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}