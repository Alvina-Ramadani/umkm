import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/app_state.dart';
import '../models/produk.dart';
import 'login_screen.dart';
import 'owner_menu_tab.dart';
import 'owner_laporan_tab.dart';

class OwnerDashboardScreen extends StatefulWidget {
  final String usernameAktif;
  final String namaPengguna;
  final bool isPemilik;

  const OwnerDashboardScreen({
    super.key,
    required this.usernameAktif,
    required this.namaPengguna,
    required this.isPemilik,
  });

  @override
  State<OwnerDashboardScreen> createState() => _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends State<OwnerDashboardScreen> {
  // Palet Tema Hijau (konsisten dengan tema aplikasi)
  static const Color _greenPrimary = Color(0xFF2E7D32);
  static const Color _greenDark = Color(0xFF1B5E20);
  static const Color _greenBg = Color(0xFFF1F8E9);
  static const Color _greenTint = Color(0xFFE8F5E9);
  static const Color _greenBorder = Color(0xFFC8E6C9);
  static const Color _creamBg = Color(0xFFFFFBEB);
  static const Color _creamBorder = Color(0xFFFDE68A);
  static const Color _blueBg = Color(0xFFF0F7FF);
  static const Color _blueBorder = Color(0xFFBFDBFE);

  int _selectedNavIndex = 0;
  bool _tampilkanMasterCode = true;

  String get _labelOwnerSingkat {
    final u = widget.usernameAktif.toLowerCase();
    if (u.contains('ibu')) return 'Ibu (Owner)';
    if (u.contains('bapak')) return 'Bapak (Owner)';
    return widget.isPemilik ? 'Pemilik' : 'Asisten Dapur';
  }

  String _namaSingkatPemilik(OwnerAccount owner) {
    final u = owner.username.toLowerCase();
    if (u.contains('ibu')) return 'Ibu';
    if (u.contains('bapak')) return 'Bapak';
    return owner.nama;
  }

  void _logout() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  void _bukaDialogEditTentangKami() {
    final judulCtrl = TextEditingController(text: AppState.judulTentangKami);
    final deskripsiCtrl = TextEditingController(text: AppState.deskripsiTentangKami);
    final komitmenCtrl = TextEditingController(text: AppState.komitmenKami);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Edit Info Tentang Kami',
          style: TextStyle(fontWeight: FontWeight.bold, color: _greenPrimary),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: judulCtrl,
                decoration: const InputDecoration(
                  labelText: 'Judul',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: deskripsiCtrl,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi Usaha',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: komitmenCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Komitmen Kami',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _greenPrimary,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              setState(() {
                AppState.judulTentangKami = judulCtrl.text.trim();
                AppState.deskripsiTentangKami = deskripsiCtrl.text.trim();
                AppState.komitmenKami = komitmenCtrl.text.trim();
              });
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Info Tentang Kami berhasil diperbarui!'),
                  backgroundColor: _greenPrimary,
                ),
              );
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _bukaDialogKelolaVoucher() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Kelola Voucher Warjok',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _greenPrimary,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const Text(
                'Nyalakan atau matikan voucher yang bisa dipakai pembeli.',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const SizedBox(height: 12),
              ...AppState.daftarVoucher.map(
                (v) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: v.tersedia ? _greenTint : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: v.tersedia ? _greenBorder : Colors.grey.shade300,
                    ),
                  ),
                  child: SwitchListTile(
                    activeColor: _greenPrimary,
                    title: Text(
                      '${v.judul} (${v.kode})',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5,
                      ),
                    ),
                    subtitle: Text(
                      '${v.syarat} • ${v.tersedia ? "Tersedia" : "Nonaktif"}',
                      style: TextStyle(
                        fontSize: 12,
                        color: v.tersedia ? _greenPrimary : Colors.red.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    value: v.tersedia,
                    onChanged: (val) async {
                      setModalState(() => v.tersedia = val);
                      setState(() {});
                      await AppState.simpanVoucherKeLokal();
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isPemilik) {
      return _buildScaffoldAsistenDapur();
    }
    return _buildScaffoldPemilik();
  }

  // ===========================================================================
  // SCAFFOLD PEMILIK (4 TAB BAWAH: PESANAN, MENU, LAPORAN, TIM & PIN)
  // ===========================================================================
  Widget _buildScaffoldPemilik() {
    final int jumlahCekQris = AppState.daftarPesanan
        .where((p) => p.status == 'Menunggu Verifikasi QRIS')
        .length;
    final int jumlahNotifResetPin = AppState.permintaanResetPinAktif.length;

    final List<Widget> halaman = [
      _buildTabPesananPemilik(),
      OwnerMenuTab(),
      OwnerLaporanTab(),
      _buildTabTimDanPin(),
    ];

    return Scaffold(
      backgroundColor: _greenBg,
      body: SafeArea(
        child: IndexedStack(
          index: _selectedNavIndex,
          children: halaman,
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedNavIndex,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: _greenPrimary,
          unselectedItemColor: Colors.grey.shade600,
          selectedFontSize: 11.5,
          unselectedFontSize: 11.5,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
          onTap: (idx) => setState(() => _selectedNavIndex = idx),
          items: [
            BottomNavigationBarItem(
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.receipt_long_outlined),
                  if (jumlahCekQris > 0)
                    Positioned(
                      right: -3,
                      top: -2,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFF2E7D32),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              activeIcon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.receipt_long),
                  if (jumlahCekQris > 0)
                    Positioned(
                      right: -3,
                      top: -2,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.orange,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              label: 'Pesanan',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.restaurant_outlined),
              activeIcon: Icon(Icons.restaurant),
              label: 'Menu',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart_outlined),
              activeIcon: Icon(Icons.bar_chart),
              label: 'Laporan',
            ),
            BottomNavigationBarItem(
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.manage_accounts_outlined),
                  if (jumlahNotifResetPin > 0)
                    Positioned(
                      right: -3,
                      top: -2,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              activeIcon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.manage_accounts),
                  if (jumlahNotifResetPin > 0)
                    Positioned(
                      right: -3,
                      top: -2,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              label: 'Tim & PIN',
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // SCAFFOLD ASISTEN DAPUR (2 TAB BAWAH: ANTREAN MASAK & ATUR STOK)
  // ===========================================================================
  Widget _buildScaffoldAsistenDapur() {
    final int idxStaf = _selectedNavIndex > 1 ? 0 : _selectedNavIndex;

    return Scaffold(
      backgroundColor: _greenBg,
      body: SafeArea(
        child: IndexedStack(
          index: idxStaf,
          children: [
            _buildTabAntreanMasakAsisten(),
            _buildTabStokMenu(isModeAsisten: true),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
        ),
        child: BottomNavigationBar(
          currentIndex: idxStaf,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: _greenPrimary,
          unselectedItemColor: Colors.grey.shade600,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
          onTap: (idx) => setState(() => _selectedNavIndex = idx),
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.soup_kitchen_outlined),
              activeIcon: Icon(Icons.soup_kitchen),
              label: 'Antrean Masak',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.inventory_2_outlined),
              activeIcon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.inventory_2),
                  Positioned(
                    right: -4,
                    top: -2,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: _greenPrimary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
              label: 'Atur Stok',
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // TAB 1 PEMILIK: PESANAN (SESUAI MOCKUP DASHBOARD PEMILIK)
  // ===========================================================================
  Widget _buildTabPesananPemilik() {
    final pesananSelesaiList = AppState.daftarPesanan.where((p) => p.status == 'Selesai').toList();
    final int totalTransaksiSelesai = AppState.baseTransaksiSelesai + pesananSelesaiList.length;
    final int omzetHariIni = AppState.baseOmzetSelesai +
        pesananSelesaiList.fold<int>(0, (sum, p) => sum + p.totalHarga);
    final int jumlahCekQris = AppState.daftarPesanan
        .where((p) => p.status == 'Menunggu Verifikasi QRIS')
        .length;
    final int jumlahSedangDibuat = AppState.daftarPesanan
        .where((p) => p.status == 'Diproses Dapur' || p.status == 'Diterima')
        .length;

    return Column(
      children: [
        // Header Hijau Dashboard Pemilik
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          color: _greenPrimary,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dashboard Pemilik • Warung Pojok',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Hari ini • Pemantauan Toko & Keuangan',
                      style: TextStyle(color: Colors.white70, fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.workspace_premium, size: 14, color: _greenPrimary),
                            const SizedBox(width: 4),
                            Text(
                              _labelOwnerSingkat,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1F2937),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: _bukaDialogEditTentangKami,
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.18),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.edit_note, size: 17, color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: _bukaDialogKelolaVoucher,
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.18),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.confirmation_number_outlined,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: _logout,
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.18),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.logout, size: 15, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Saklar Warung Buka / Tutup (pill sesuai mockup)
                  GestureDetector(
                    onTap: () {
                      setState(() => AppState.isWarungBuka = !AppState.isWarungBuka);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            AppState.isWarungBuka
                                ? 'Status Warung diubah menjadi BUKA.'
                                : 'Status Warung diubah menjadi TUTUP.',
                          ),
                          backgroundColor: AppState.isWarungBuka ? _greenPrimary : Colors.red.shade700,
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.22),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white30),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 28,
                            height: 16,
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: AppState.isWarungBuka ? const Color(0xFF4CAF50) : Colors.red.shade400,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Align(
                              alignment: AppState.isWarungBuka ? Alignment.centerRight : Alignment.centerLeft,
                              child: Container(
                                width: 12,
                                height: 12,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 7),
                          Text(
                            AppState.isWarungBuka ? 'Warung Buka' : 'Warung Tutup',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Isi Scrollable
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildBannerNotifLupaPinStaf(),

                // 4 Kartu Ringkasan Atas (2x2 Grid sesuai mockup)
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.monetization_on_outlined,
                        iconColor: Colors.amber.shade800,
                        label: 'Omzet Hari Ini',
                        value: formatRupiah(omzetHariIni),
                        valueColor: _greenPrimary,
                        subtitle: '$totalTransaksiSelesai transaksi selesai',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.check,
                        iconColor: _greenPrimary,
                        label: 'Pesanan Selesai',
                        value: '$totalTransaksiSelesai Pesanan',
                        valueColor: const Color(0xFF111827),
                        subtitle: '+${pesananSelesaiList.length} Baru selesai',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.warning_amber_rounded,
                        iconColor: Colors.orange.shade700,
                        label: 'Cek QRIS',
                        value: '$jumlahCekQris Baru',
                        valueColor: Colors.orange.shade800,
                        subtitle: 'Menunggu verifikasi',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.soup_kitchen_outlined,
                        iconColor: Colors.brown.shade600,
                        label: 'Dapur',
                        value: jumlahSedangDibuat > 0 ? 'Aktif' : 'Siap',
                        valueColor: const Color(0xFF111827),
                        subtitle: '$jumlahSedangDibuat sedang dibuat',
                        trailingEmoji: jumlahSedangDibuat > 0 ? '🔥' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Judul Bagian: Pesanan Masuk & Verifikasi Bayar
                Row(
                  children: [
                    const Icon(Icons.move_to_inbox_outlined, size: 19, color: _greenPrimary),
                    const SizedBox(width: 7),
                    Text(
                      'Pesanan Masuk & Verifikasi Bayar ($jumlahCekQris)',
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF111827),
                      ),
                    ),
                    if (jumlahCekQris > 0) ...[
                      const SizedBox(width: 5),
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: _greenPrimary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),

                // Daftar Kartu Pesanan
                ...AppState.daftarPesanan.map(_buildKartuPesananPemilik),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBannerNotifLupaPinStaf() {
    final daftarNotif = AppState.permintaanResetPinAktif;
    if (daftarNotif.isEmpty) return const SizedBox.shrink();

    return Column(
      children: daftarNotif.map((req) {
        final staf = AppState.cariStaf(req.usernameStaf);
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF7ED),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFFDBA74), width: 1.3),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.notifications_active, size: 18, color: Colors.orange.shade800),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      'Notifikasi Lupa PIN Staf',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                        color: Colors.orange.shade900,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      setState(() {
                        AppState.selesaikanPermintaanResetPinStaf(req.usernameStaf);
                      });
                    },
                    child: const Icon(Icons.close, size: 18, color: Colors.black45),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                '${req.namaStaf} (@${req.usernameStaf}) meminta reset PIN • ${req.waktu}',
                style: const TextStyle(fontSize: 12.5, color: Color(0xFF374151)),
              ),
              const SizedBox(height: 10),
              if (staf != null)
                SizedBox(
                  height: 36,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _greenPrimary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                    onPressed: () => _tampilkanModalResetPinAsisten(staf),
                    icon: const Icon(Icons.key_outlined, size: 16),
                    label: const Text(
                      'Reset PIN Sekarang',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    required Color valueColor,
    required String subtitle,
    String? trailingEmoji,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: iconColor),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontSize: 11.5, color: Colors.black54, fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              Flexible(
                child: Text(
                  value,
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: valueColor),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (trailingEmoji != null) ...[
                const SizedBox(width: 4),
                Text(trailingEmoji, style: const TextStyle(fontSize: 15)),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 11, color: Colors.black54),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildKartuPesananPemilik(Pesanan pesanan) {
    final bool isSelesai = pesanan.status == 'Selesai';
    final bool isDibatalkan = pesanan.status == 'Dibatalkan';
    final bool isMenungguQris = pesanan.status == 'Menunggu Verifikasi QRIS';
    final bool isDiterima = pesanan.status == 'Diterima';
    final bool isDiproses = pesanan.status == 'Diproses Dapur';

    // Kartu ringkas untuk pesanan yang sudah Selesai (seperti #WP-014 di mockup)
    if (isSelesai || isDibatalkan) {
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${pesanan.id} • ${pesanan.namaPelanggan} • ${formatRupiah(pesanan.totalHarga)}',
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: Color(0xFF111827)),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isSelesai ? _greenTint : Colors.red.shade50,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    pesanan.status,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isSelesai ? _greenPrimary : Colors.red.shade700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ...pesanan.items.map(
              (item) => Text(
                '${item.jumlah}x ${item.namaProduk}',
                style: const TextStyle(fontSize: 12.5, color: Colors.black87),
              ),
            ),
          ],
        ),
      );
    }

    // Kartu detail untuk pesanan aktif / menunggu verifikasi QRIS (seperti #WP-015 di mockup)
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isMenungguQris ? _greenBorder : const Color(0xFFE5E7EB), width: 1.3),
        boxShadow: [
          BoxShadow(
            color: _greenPrimary.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header ID + Nama + Total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${pesanan.id} • ${pesanan.namaPelanggan}',
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: Color(0xFF111827)),
                ),
              ),
              Text(
                formatRupiah(pesanan.totalHarga),
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: _greenPrimary),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              const Icon(Icons.chat_bubble_outline, size: 13, color: Colors.black54),
              const SizedBox(width: 5),
              Text(
                '${pesanan.noWa} • ${pesanan.waktu}',
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
          const Divider(height: 20),

          // Daftar Item & Rincian Topping
          ...pesanan.items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${item.jumlah}x ${item.namaProduk}',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: Color(0xFF1F2937)),
                  ),
                  if (item.catatan != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        '• ${item.catatan}',
                        style: const TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                    ),
                  if (item.rincianItem != null)
                    ...item.rincianItem!.map(
                      (r) => Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          '• $r',
                          style: const TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Kotak Bukti QRIS Diupload + Tombol Lihat Bukti (saat Menunggu Verifikasi QRIS)
          if (isMenungguQris) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: _creamBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _creamBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(Icons.camera_alt_outlined, size: 16, color: Colors.amber.shade800),
                      const SizedBox(width: 6),
                      Text(
                        'Bukti QRIS Diupload',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.amber.shade900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  SizedBox(
                    height: 38,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _greenPrimary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                      ),
                      onPressed: () => _tampilkanPopupVerifikasiQris(pesanan),
                      icon: const Icon(Icons.visibility_outlined, size: 17),
                      label: const Text(
                        'Lihat Bukti',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Kotak Info Kurir / Ojol (jika tersedia)
          if (pesanan.infoKurir != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: _blueBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _blueBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.two_wheeler, size: 16, color: Colors.blue.shade800),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          pesanan.infoKurir!,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Colors.blue.shade900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (pesanan.platKurir != null) ...[
                    const SizedBox(height: 3),
                    Padding(
                      padding: const EdgeInsets.only(left: 22),
                      child: Text(
                        'Plat Nomor: ${pesanan.platKurir}',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF1F2937)),
                      ),
                    ),
                  ],
                  if (pesanan.catatanKurir != null) ...[
                    const SizedBox(height: 2),
                    Padding(
                      padding: const EdgeInsets.only(left: 22),
                      child: Text(
                        pesanan.catatanKurir!,
                        style: const TextStyle(fontSize: 11, color: Colors.black54),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],

          const SizedBox(height: 12),

          // 3 Tombol Ubah Status Pesanan: Diterima | Lagi Dibuat | Selesai
          Row(
            children: [
              Expanded(
                child: _buildTombolStatus(
                  label: 'Diterima',
                  icon: Icons.check,
                  isActive: isDiterima,
                  activeBg: _greenTint,
                  activeFg: _greenDark,
                  activeBorder: _greenPrimary,
                  onTap: () {
                    setState(() => pesanan.status = 'Diterima');
                    AppState.simpanPesananKeFirestore(pesanan);
                    _showSnack('Status ${pesanan.id} diubah ke Diterima.');
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildTombolStatus(
                  label: 'Lagi Dibuat',
                  icon: Icons.soup_kitchen_outlined,
                  isActive: isDiproses,
                  activeBg: Colors.orange.shade700,
                  activeFg: Colors.white,
                  activeBorder: Colors.orange.shade700,
                  onTap: () {
                    setState(() => pesanan.status = 'Diproses Dapur');
                    AppState.simpanPesananKeFirestore(pesanan);
                    _showSnack('Status ${pesanan.id} diubah ke Lagi Dibuat.');
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildTombolStatus(
                  label: 'Selesai',
                  icon: Icons.check,
                  isActive: false,
                  activeBg: _greenPrimary,
                  activeFg: Colors.white,
                  activeBorder: _greenPrimary,
                  idleBorder: _greenPrimary,
                  idleFg: _greenPrimary,
                  onTap: () {
                    setState(() => pesanan.status = 'Selesai');
                    AppState.simpanPesananKeFirestore(pesanan);
                    _showSnack('Pesanan ${pesanan.id} ditandai Selesai!');
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTombolStatus({
    required String label,
    required IconData icon,
    required bool isActive,
    required Color activeBg,
    required Color activeFg,
    required Color activeBorder,
    Color idleBorder = const Color(0xFFD1D5DB),
    Color idleFg = const Color(0xFF374151),
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
        decoration: BoxDecoration(
          color: isActive ? activeBg : Colors.white,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: isActive ? activeBorder : idleBorder),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: isActive ? activeFg : idleFg),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: isActive ? activeFg : idleFg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // POP-UP VERIFIKASI PEMBAYARAN QRIS (SESUAI MOCKUP QRIS)
  // ===========================================================================
  void _tampilkanPopupVerifikasiQris(Pesanan pesanan) {
    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Tombol close X kanan atas
                Align(
                  alignment: Alignment.centerRight,
                  child: InkWell(
                    onTap: () => Navigator.pop(ctx),
                    borderRadius: BorderRadius.circular(20),
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(Icons.close, size: 22, color: Colors.black54),
                    ),
                  ),
                ),
                // Ikon HP centang
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: _greenTint,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.phone_android_rounded, color: _greenPrimary, size: 26),
                ),
                const SizedBox(height: 10),
                Text(
                  'Verifikasi Pembayaran QRIS ${pesanan.id}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF111827)),
                ),
                const SizedBox(height: 4),
                Text(
                  'Pelanggan: ${pesanan.namaPelanggan} • Total Tagihan: ${formatRupiah(pesanan.totalHarga)}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
                const SizedBox(height: 14),

                // Kartu Struk Transfer Berhasil
                GestureDetector(
                  onTap: () => _tampilkanStrukPerbesar(pesanan),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(14, 16, 14, 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          const CircleAvatar(
                            radius: 18,
                            backgroundColor: _greenPrimary,
                            child: Icon(Icons.check, color: Colors.white, size: 22),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'TRANSFER BERHASIL',
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, letterSpacing: 0.4),
                          ),
                          const Text(
                            'Transaksi Sukses',
                            style: TextStyle(fontSize: 11, color: Colors.black54),
                          ),
                          const Divider(height: 20),
                          _rowStrukQris('Nominal', formatRupiah(pesanan.totalHarga), isBoldValue: true, largeValue: true),
                          const SizedBox(height: 6),
                          _rowStrukQris('Penerima', 'WARUNG POJOK TANGERANG', isBoldValue: true),
                          _rowStrukQris('NMID/Rekening', 'QRIS Warung Pojok', isBoldValue: true),
                          _rowStrukQris('Tanggal & Waktu', pesanan.waktuBayar, isBoldValue: true),
                          _rowStrukQris('Bank/Sumber', pesanan.bankSumber, isBoldValue: true),
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: const Color(0xFFD1D5DB)),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.zoom_in, size: 14, color: Colors.black54),
                                  SizedBox(width: 4),
                                  Text(
                                    'Sentuh untuk perbesar',
                                    style: TextStyle(fontSize: 10.5, color: Colors.black54, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Kotak Info Hijau Kesesuaian Nominal
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: _greenTint,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _greenBorder),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.info_outline, size: 16, color: _greenPrimary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Bukti transfer sesuai nominal ${formatRupiah(pesanan.totalHarga)} ke rekening QRIS Warung Pojok.',
                          style: const TextStyle(fontSize: 11.5, color: _greenDark, height: 1.35),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 2 Tombol Aksi: Tolak / Tidak Valid & Valid & Teruskan ke Dapur
                Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: SizedBox(
                        height: 44,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red.shade700,
                            side: BorderSide(color: Colors.red.shade400),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          onPressed: () {
                            setState(() => pesanan.status = 'Dibatalkan');
                            AppState.simpanPesananKeFirestore(pesanan);
                            Navigator.pop(ctx);
                            _showSnack('Bukti QRIS ${pesanan.id} ditolak / pesanan dibatalkan.', isError: true);
                          },
                          child: const Text(
                            '× Tolak / Tidak Valid',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 6,
                      child: SizedBox(
                        height: 44,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _greenPrimary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          onPressed: () {
                            setState(() => pesanan.status = 'Diproses Dapur');
                            AppState.simpanPesananKeFirestore(pesanan);
                            Navigator.pop(ctx);
                            _showSnack('QRIS ${pesanan.id} valid! Pesanan diteruskan ke Dapur.');
                          },
                          child: const Text(
                            '✓ Valid & Teruskan ke Dapur',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _tampilkanStrukPerbesar(Pesanan pesanan) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Detail Bukti ${pesanan.id}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 26,
              backgroundColor: _greenPrimary,
              child: Icon(Icons.check, color: Colors.white, size: 30),
            ),
            const SizedBox(height: 10),
            const Text('TRANSFER BERHASIL', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            const SizedBox(height: 6),
            Text(
              formatRupiah(pesanan.totalHarga),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: _greenPrimary),
            ),
            const Divider(height: 22),
            _rowStrukQris('Ref QRIS', pesanan.kodeRefQris, isBoldValue: true),
            _rowStrukQris('Penerima', 'WARUNG POJOK TANGERANG', isBoldValue: true),
            _rowStrukQris('Waktu', pesanan.waktuBayar, isBoldValue: true),
            _rowStrukQris('Sumber', pesanan.bankSumber, isBoldValue: true),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup', style: TextStyle(color: _greenPrimary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _rowStrukQris(String label, String value, {bool isBoldValue = false, bool largeValue = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 11.5, color: Colors.black54)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: largeValue ? 16 : 11.5,
                fontWeight: isBoldValue ? FontWeight.w800 : FontWeight.w500,
                color: const Color(0xFF111827),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // TAB 2 PEMILIK & ASISTEN: CEK KETERSEDIAAN MENU & TOPPING (DENGAN FOTO MENU)
  // ===========================================================================
  Widget _buildTabStokMenu({required bool isModeAsisten}) {
    final menuUtama = AppState.daftarStok.where((e) => e.kategori == 'Menu Utama').toList();
    final toppingTambahan = AppState.daftarStok.where((e) => e.kategori == 'Topping Tambahan').toList();

    return Column(
      children: [
        // Header Hijau
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          color: _greenPrimary,
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cek Ketersediaan Menu & Topping',
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Kelola Stok Bahan Dapur • Warung Pojok',
                      style: TextStyle(color: Colors.white70, fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isModeAsisten ? 'Akun: Asisten Dapur' : 'Akun: $_labelOwnerSingkat',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF1F2937)),
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap: _logout,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.logout, size: 15, color: Colors.white),
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tip box kuning
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _creamBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _creamBorder),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.lightbulb_outline, size: 18, color: Colors.amber.shade800),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Matikan tombol jika bahan habis di dapur agar pembeli tidak bisa memesan.',
                          style: TextStyle(fontSize: 12, color: Color(0xFF374151)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                const Text(
                  'Menu Utama',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF111827)),
                ),
                const SizedBox(height: 10),
                ...menuUtama.map((item) => _buildKartuStok(item, showImage: true)),

                const SizedBox(height: 14),
                const Text(
                  'Topping Tambahan',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF111827)),
                ),
                const SizedBox(height: 10),
                ...toppingTambahan.map((item) => _buildKartuStok(item, showImage: true)),

                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: _greenTint,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _greenBorder),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.check, size: 16, color: _greenPrimary),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Perubahan stok langsung diperbarui ke menu pembeli secara real-time.',
                          style: TextStyle(fontSize: 12, color: _greenDark, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildKartuStok(MenuStokItem item, {required bool showImage}) {
    final d = detailMenu[item.id];
    final foto = gambarMenu(d?.foto, asetFoto(item), 54);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: item.tersedia ? Colors.white : const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          if (showImage) ...[
            item.tersedia
                ? foto
                : ColorFiltered(
                    colorFilter: const ColorFilter.mode(
                      Colors.grey,
                      BlendMode.saturation,
                    ),
                    child: foto,
                  ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.nama,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Color(0xFF111827)),
                ),
                const SizedBox(height: 2),
                Text(
                  item.deskripsi,
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizedBox(
                height: 30,
                child: Switch(
                  value: item.tersedia,
                  activeColor: Colors.white,
                  activeTrackColor: _greenPrimary,
                  inactiveThumbColor: Colors.white,
                  inactiveTrackColor: Colors.grey.shade400,
                  onChanged: (val) async {
                    setState(() => item.tersedia = val);
                    await AppState.simpanMenuKeLokal();
                  },
                ),
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    item.tersedia ? Icons.check_circle : Icons.cancel,
                    size: 13,
                    color: item.tersedia ? _greenPrimary : Colors.red.shade600,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    item.tersedia ? 'Tersedia' : 'Habis',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: item.tersedia ? _greenPrimary : Colors.red.shade700,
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

  // ===========================================================================
  // TAB 3 PEMILIK: LAPORAN OMZET
  // ===========================================================================

  // ===========================================================================
  // TAB 4 PEMILIK: KELOLA AKUN TIM & PIN (SESUAI MOCKUP TIM & PIN)
  // ===========================================================================
  Widget _buildTabTimDanPin() {
    final int totalAktif = AppState.daftarPemilik.length +
        AppState.daftarStaf.where((s) => s.aktif).length;

    return Column(
      children: [
        // Header Hijau Kelola Akun Tim & PIN + Tombol + Tambah Staf
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          color: _greenPrimary,
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kelola Akun Tim & PIN',
                      style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Warung Pojok Tangerang • Dashboard Pemilik',
                      style: TextStyle(color: Colors.white70, fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: _greenPrimary,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: _tampilkanModalTambahStaf,
                icon: const Icon(Icons.add, size: 17),
                label: const Text('Tambah Staf', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildBannerNotifLupaPinStaf(),

                // Kotak Kuning: Kode Pemulihan Warung (Master Code)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _creamBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _creamBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.shield_outlined, size: 17, color: Colors.amber.shade800),
                          const SizedBox(width: 6),
                          const Text(
                            'Kode Pemulihan Warung (Master Code)',
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: Color(0xFF1F2937)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(9),
                              border: Border.all(color: const Color(0xFFD1D5DB)),
                            ),
                            child: Text(
                              _tampilkanMasterCode ? AppState.masterCode : '•••••••',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.5,
                                color: Color(0xFF111827),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          IconButton(
                            onPressed: () => setState(() => _tampilkanMasterCode = !_tampilkanMasterCode),
                            icon: Icon(
                              _tampilkanMasterCode ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                              size: 20,
                              color: Colors.black54,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.lock_outline, size: 18, color: Colors.black45),
                          const Spacer(),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: _greenPrimary,
                              side: const BorderSide(color: _greenPrimary),
                              backgroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            onPressed: _tampilkanDialogUbahMasterCode,
                            icon: const Icon(Icons.edit_outlined, size: 15),
                            label: const Text('Ubah Kode', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Gunakan kode ini untuk atur ulang PIN mandiri jika Ibu/Bapak lupa.',
                        style: TextStyle(fontSize: 11.5, color: Colors.black54),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Judul Daftar Akun Warung (X Aktif)
                Row(
                  children: [
                    const Icon(Icons.groups_outlined, size: 20, color: Color(0xFF374151)),
                    const SizedBox(width: 7),
                    Text(
                      'Daftar Akun Warung ($totalAktif Aktif)',
                      style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: Color(0xFF111827)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Kartu Akun Pemilik (Ibu, Bapak, dst.)
                ...AppState.daftarPemilik.map(_buildKartuPemilik),

                // Kartu Akun Staf / Asisten Dapur
                ...AppState.daftarStaf.map(_buildKartuStaf),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildKartuPemilik(OwnerAccount owner) {
    final bool isAkunSaya = owner.username.toLowerCase() == widget.usernameAktif.toLowerCase();
    final String namaSingkat = _namaSingkatPemilik(owner);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                owner.nama,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5, color: Color(0xFF111827)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _greenTint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.workspace_premium, size: 13, color: _greenPrimary),
                    SizedBox(width: 3),
                    Text(
                      'Owner (Akses Penuh)',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: _greenDark),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Username: ${owner.username} • ${owner.noWa}',
            style: const TextStyle(fontSize: 12.5, color: Color(0xFF374151)),
          ),
          const SizedBox(height: 3),
          const Text(
            'Akses penuh pesanan, keuangan, menu, & tim',
            style: TextStyle(fontSize: 11.5, color: Colors.black54),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 42,
            child: isAkunSaya
                ? ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _greenPrimary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () => _tampilkanModalGantiPinPribadi(owner),
                    icon: const Icon(Icons.key_outlined, size: 17),
                    label: const Text('Ganti PIN Saya', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                  )
                : OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _greenPrimary,
                      side: const BorderSide(color: _greenPrimary),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () => _tampilkanModalResetPinPemilikLain(owner),
                    icon: const Icon(Icons.key_outlined, size: 17),
                    label: Text(
                      'Reset PIN $namaSingkat',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildKartuStaf(StaffMember staf) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      staf.nama,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5, color: Color(0xFF111827)),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        staf.peran,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF4B5563)),
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 28,
                    child: Switch(
                      value: staf.aktif,
                      activeColor: Colors.white,
                      activeTrackColor: _greenPrimary,
                      onChanged: (val) {
                        setState(() => staf.aktif = val);
                        _showSnack(
                          val
                              ? 'Akun ${staf.username} diaktifkan.'
                              : 'Akun ${staf.username} dinonaktifkan.',
                        );
                      },
                    ),
                  ),
                  Text(
                    staf.aktif ? 'Aktif' : 'Nonaktif',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: staf.aktif ? _greenPrimary : Colors.grey,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Username: ${staf.username} • Akses khusus antrean dapur & status pesanan',
            style: const TextStyle(fontSize: 12, color: Color(0xFF374151)),
          ),
          const SizedBox(height: 3),
          const Text(
            'Tidak bisa melihat omzet, laporan keuangan, atau data tim',
            style: TextStyle(fontSize: 11.5, color: Colors.black54),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 42,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: _greenPrimary,
                side: const BorderSide(color: _greenPrimary),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () => _tampilkanModalResetPinAsisten(staf),
              icon: const Icon(Icons.key_outlined, size: 17),
              label: const Text(
                'Reset PIN Asisten',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // MODAL 1: GANTI PIN PRIBADI PEMILIK (SESUAI MOCKUP GANTI PIN PRIBADI)
  // ===========================================================================
  void _tampilkanModalGantiPinPribadi(OwnerAccount owner) {
    final pinLamaCtrl = TextEditingController();
    final pinBaruCtrl = TextEditingController();
    final konfirmasiCtrl = TextEditingController();
    bool obscureLama = true;
    bool obscureBaru = false;
    bool obscureKonf = false;
    String? errorMsg;
    final String namaSingkat = _namaSingkatPemilik(owner);

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDlg) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              clipBehavior: Clip.antiAlias,
              insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header Hijau Modal
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(18, 16, 12, 16),
                      color: _greenPrimary,
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Ganti PIN Pribadi ($namaSingkat)',
                                  style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Akun Pemilik: ${owner.username} • Warung Pojok',
                                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(ctx),
                            icon: const Icon(Icons.close, color: Colors.white),
                          ),
                        ],
                      ),
                    ),

                    // Body Modal
                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _modalLabel('Masukkan PIN Lama (4 Angka):'),
                          TextField(
                            controller: pinLamaCtrl,
                            keyboardType: TextInputType.number,
                            obscureText: obscureLama,
                            maxLength: 4,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            decoration: _modalInputDeco(
                              prefixIcon: Icons.key_outlined,
                              hintText: '••••',
                              suffix: IconButton(
                                icon: Icon(obscureLama ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20),
                                onPressed: () => setDlg(() => obscureLama = !obscureLama),
                              ),
                            ),
                          ),
                          _modalHelper('Masukkan 4 angka PIN $namaSingkat yang digunakan saat ini'),
                          const SizedBox(height: 14),

                          _modalLabel('Buat PIN Baru (4 Angka):'),
                          TextField(
                            controller: pinBaruCtrl,
                            keyboardType: TextInputType.number,
                            obscureText: obscureBaru,
                            maxLength: 4,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            decoration: _modalInputDeco(
                              prefixIcon: Icons.lock_outline,
                              hintText: '5678',
                              suffix: IconButton(
                                icon: Icon(obscureBaru ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20),
                                onPressed: () => setDlg(() => obscureBaru = !obscureBaru),
                              ),
                            ),
                          ),
                          _modalHelper('Buat 4 angka rahasia baru yang mudah $namaSingkat ingat'),
                          const SizedBox(height: 14),

                          _modalLabel('Konfirmasi PIN Baru:'),
                          TextField(
                            controller: konfirmasiCtrl,
                            keyboardType: TextInputType.number,
                            obscureText: obscureKonf,
                            maxLength: 4,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            decoration: _modalInputDeco(
                              prefixIcon: Icons.verified_user_outlined,
                              hintText: '5678',
                              suffix: IconButton(
                                icon: Icon(obscureKonf ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20),
                                onPressed: () => setDlg(() => obscureKonf = !obscureKonf),
                              ),
                            ),
                          ),
                          _modalHelper('Masukkan ulang 4 angka PIN baru yang sama'),
                          const SizedBox(height: 14),

                          Container(
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              color: _creamBg,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: _creamBorder),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.lightbulb_outline, size: 17, color: Colors.amber.shade800),
                                const SizedBox(width: 8),
                                const Expanded(
                                  child: Text(
                                    'Gunakan 4 angka yang mudah diingat untuk masuk ke Dashboard Pemilik.',
                                    style: TextStyle(fontSize: 12, color: Color(0xFF374151)),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          if (errorMsg != null) ...[
                            const SizedBox(height: 10),
                            Text(errorMsg!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                          ],
                          const SizedBox(height: 16),

                          Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 44,
                                  child: OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: const Color(0xFF374151),
                                      side: const BorderSide(color: Color(0xFFD1D5DB)),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                    onPressed: () => Navigator.pop(ctx),
                                    child: const Text('Batal', style: TextStyle(fontWeight: FontWeight.w700)),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: SizedBox(
                                  height: 44,
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: _greenPrimary,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                    onPressed: () {
                                      final lama = pinLamaCtrl.text.trim();
                                      final baru = pinBaruCtrl.text.trim();
                                      final konf = konfirmasiCtrl.text.trim();

                                      if (owner.pin != null && lama != owner.pin) {
                                        setDlg(() => errorMsg = 'PIN lama tidak sesuai.');
                                        return;
                                      }
                                      if (baru.length != 4 || konf.length != 4) {
                                        setDlg(() => errorMsg = 'PIN baru wajib 4 angka.');
                                        return;
                                      }
                                      if (baru != konf) {
                                        setDlg(() => errorMsg = 'Konfirmasi PIN baru tidak cocok.');
                                        return;
                                      }

                                      setState(() {
                                        owner.pin = baru;
                                        owner.sudahAktivasi = true;
                                      });
                                      Navigator.pop(ctx);
                                      _showSnack('PIN ${owner.username} berhasil diperbarui!');
                                    },
                                    icon: const Icon(Icons.key_outlined, size: 16),
                                    label: const Text('Simpan PIN Baru', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ===========================================================================
  // MODAL 2: RESET PIN ASISTEN DAPUR (SESUAI MOCKUP RESET PIN ASISTEN)
  // ===========================================================================
  void _tampilkanModalResetPinAsisten(StaffMember staf) {
    final pinBaruCtrl = TextEditingController();
    bool obscurePin = false;
    String? errorMsg;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDlg) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              clipBehavior: Clip.antiAlias,
              insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header Hijau Modal
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(18, 16, 12, 16),
                      color: _greenPrimary,
                      child: Row(
                        children: [
                          const Icon(Icons.lock_outline, color: Colors.white, size: 22),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Reset PIN ${staf.nama}',
                                  style: const TextStyle(color: Colors.white, fontSize: 16.5, fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 2),
                                const Text(
                                  'Dashboard Pemilik • Kelola Akun Tim',
                                  style: TextStyle(color: Colors.white70, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(ctx),
                            icon: const Icon(Icons.close, color: Colors.white),
                          ),
                        ],
                      ),
                    ),

                    // Body Modal
                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Info Akun Asisten
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: _greenTint,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: _greenBorder),
                            ),
                            child: Row(
                              children: [
                                const CircleAvatar(
                                  radius: 18,
                                  backgroundColor: Colors.white,
                                  child: Icon(Icons.restaurant, color: _greenPrimary, size: 19),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Akun: ${staf.username}',
                                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                                      ),
                                      Text(
                                        '${staf.peran} • Tanpa Akses Keuangan',
                                        style: const TextStyle(fontSize: 11.5, color: Colors.black54),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    staf.peran,
                                    style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: _greenDark),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          _modalLabel('Masukkan PIN Baru untuk Asisten (4 Angka):'),
                          TextField(
                            controller: pinBaruCtrl,
                            keyboardType: TextInputType.number,
                            obscureText: obscurePin,
                            maxLength: 4,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            decoration: _modalInputDeco(
                              prefixIcon: Icons.lock_outline,
                              hintText: '1122',
                              suffix: IconButton(
                                icon: Icon(obscurePin ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 20),
                                onPressed: () => setDlg(() => obscurePin = !obscurePin),
                              ),
                            ),
                          ),
                          _modalHelper('Masukkan 4 angka baru yang mudah diingat asisten'),
                          const SizedBox(height: 14),

                          Container(
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              color: _creamBg,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: _creamBorder),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.lightbulb_outline, size: 17, color: Colors.amber.shade800),
                                const SizedBox(width: 8),
                                const Expanded(
                                  child: Text(
                                    'Beritahukan PIN baru ini kepada asisten agar bisa langsung masuk ke antrean dapur.',
                                    style: TextStyle(fontSize: 12, color: Color(0xFF374151)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Row(
                            children: [
                              Icon(Icons.check, size: 15, color: _greenPrimary),
                              SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'PIN lama otomatis hangus dan digantikan oleh PIN baru ini.',
                                  style: TextStyle(fontSize: 11.5, color: Colors.black87),
                                ),
                              ),
                            ],
                          ),

                          if (errorMsg != null) ...[
                            const SizedBox(height: 10),
                            Text(errorMsg!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                          ],
                          const SizedBox(height: 16),

                          SizedBox(
                            height: 46,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _greenPrimary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              onPressed: () {
                                final pinBaru = pinBaruCtrl.text.trim();
                                if (pinBaru.length != 4) {
                                  setDlg(() => errorMsg = 'PIN baru wajib terdiri dari 4 angka.');
                                  return;
                                }
                                setState(() {
                                  staf.pin = pinBaru;
                                  AppState.selesaikanPermintaanResetPinStaf(staf.username);
                                });
                                Navigator.pop(ctx);
                                _showSnack('PIN ${staf.username} berhasil diperbarui menjadi $pinBaru.');
                              },
                              icon: const Icon(Icons.key_outlined, size: 17),
                              label: const Text(
                                'Perbarui PIN Asisten',
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // Modal Reset PIN Pemilik Lain (misalnya Reset PIN Bapak)
  void _tampilkanModalResetPinPemilikLain(OwnerAccount owner) {
    final pinBaruCtrl = TextEditingController();
    bool obscurePin = false;
    String? errorMsg;
    final String namaSingkat = _namaSingkatPemilik(owner);

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDlg) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              clipBehavior: Clip.antiAlias,
              insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(18, 16, 12, 16),
                      color: _greenPrimary,
                      child: Row(
                        children: [
                          const Icon(Icons.lock_outline, color: Colors.white, size: 22),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Reset PIN $namaSingkat',
                                  style: const TextStyle(color: Colors.white, fontSize: 16.5, fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Akun: ${owner.username} • Dashboard Pemilik',
                                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(ctx),
                            icon: const Icon(Icons.close, color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _modalLabel('Masukkan PIN Baru untuk $namaSingkat (4 Angka):'),
                          TextField(
                            controller: pinBaruCtrl,
                            keyboardType: TextInputType.number,
                            obscureText: obscurePin,
                            maxLength: 4,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            decoration: _modalInputDeco(
                              prefixIcon: Icons.lock_outline,
                              hintText: '1234',
                              suffix: IconButton(
                                icon: Icon(obscurePin ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 20),
                                onPressed: () => setDlg(() => obscurePin = !obscurePin),
                              ),
                            ),
                          ),
                          if (errorMsg != null) ...[
                            const SizedBox(height: 8),
                            Text(errorMsg!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                          ],
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 46,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _greenPrimary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              onPressed: () {
                                final pinBaru = pinBaruCtrl.text.trim();
                                if (pinBaru.length != 4) {
                                  setDlg(() => errorMsg = 'PIN baru wajib 4 angka.');
                                  return;
                                }
                                setState(() {
                                  owner.pin = pinBaru;
                                  owner.sudahAktivasi = true;
                                });
                                Navigator.pop(ctx);
                                _showSnack('PIN ${owner.username} berhasil direset menjadi $pinBaru.');
                              },
                              icon: const Icon(Icons.key_outlined, size: 17),
                              label: Text('Perbarui PIN $namaSingkat', style: const TextStyle(fontWeight: FontWeight.w700)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ===========================================================================
  // MODAL 3: TAMBAH AKUN STAF BARU (SESUAI MOCKUP TAMBAH STAF)
  // ===========================================================================
  void _tampilkanModalTambahStaf() {
    final namaCtrl = TextEditingController();
    final usernameCtrl = TextEditingController();
    final pinCtrl = TextEditingController();
    bool isRoleOwner = false; // false = Staf Dapur (default rekomendasi), true = Pemilik / Owner
    bool obscurePin = true;
    String? errorMsg;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDlg) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              clipBehavior: Clip.antiAlias,
              insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header Hijau Modal
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(18, 16, 12, 16),
                      color: _greenPrimary,
                      child: Row(
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Tambah Akun Staf Baru',
                                  style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Dashboard Pemilik • Warung Pojok Tangerang',
                                  style: TextStyle(color: Colors.white70, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(ctx),
                            icon: const Icon(Icons.close, color: Colors.white),
                          ),
                        ],
                      ),
                    ),

                    // Body Modal
                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _modalLabel('Nama Lengkap Staf'),
                          TextField(
                            controller: namaCtrl,
                            decoration: _modalInputDeco(
                              prefixIcon: Icons.person_outline,
                              hintText: 'Mbak Rina',
                            ),
                          ),
                          _modalHelper('Contoh: Mbak Rina, Mas Joko, dll.'),
                          const SizedBox(height: 14),

                          _modalLabel('Username Login (Tanpa Spasi)'),
                          TextField(
                            controller: usernameCtrl,
                            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9_]'))],
                            decoration: _modalInputDeco(
                              prefixIcon: Icons.alternate_email,
                              hintText: 'asisten_2',
                            ),
                          ),
                          _modalHelper('Digunakan staf untuk login di HP masing-masing'),
                          const SizedBox(height: 14),

                          _modalLabel('Pilih Hak Akses (Role):'),
                          const SizedBox(height: 4),

                          // Pilihan Role 1: Staf Dapur (Rekomendasi Staf)
                          InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => setDlg(() => isRoleOwner = false),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: !isRoleOwner ? _greenTint : Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: !isRoleOwner ? _greenPrimary : const Color(0xFFD1D5DB),
                                  width: !isRoleOwner ? 1.6 : 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        !isRoleOwner ? Icons.radio_button_checked : Icons.radio_button_off,
                                        color: !isRoleOwner ? _greenPrimary : Colors.grey,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      if (!isRoleOwner)
                                        const Text(
                                          'SELECTED / ACTIVE',
                                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: _greenPrimary),
                                        ),
                                      const Spacer(),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: _greenPrimary,
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: const Text(
                                          'Rekomendasi Staf',
                                          style: TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w700),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  const Padding(
                                    padding: EdgeInsets.only(left: 28),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Staf Dapur (Hanya Antrean Masak & Stok)',
                                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                                        ),
                                        SizedBox(height: 3),
                                        Text(
                                          'Hanya bisa melihat pesanan masuk, update status masak, & matikan menu habis. Tidak bisa melihat omzet/keuangan.',
                                          style: TextStyle(fontSize: 11.5, color: Colors.black54, height: 1.3),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Pilihan Role 2: Pemilik / Owner
                          InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => setDlg(() => isRoleOwner = true),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isRoleOwner ? _greenTint : Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isRoleOwner ? _greenPrimary : const Color(0xFFD1D5DB),
                                  width: isRoleOwner ? 1.6 : 1,
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    isRoleOwner ? Icons.radio_button_checked : Icons.radio_button_off,
                                    color: isRoleOwner ? _greenPrimary : Colors.grey,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  const Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Pemilik / Owner (Akses Penuh & Keuangan)',
                                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                                        ),
                                        SizedBox(height: 3),
                                        Text(
                                          'Akses penuh verifikasi QRIS, keuangan, kelola menu, dan atur akun tim.',
                                          style: TextStyle(fontSize: 11.5, color: Colors.black54, height: 1.3),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),

                          _modalLabel('Buat PIN Awal (4 Angka)'),
                          TextField(
                            controller: pinCtrl,
                            keyboardType: TextInputType.number,
                            obscureText: obscurePin,
                            maxLength: 4,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            decoration: _modalInputDeco(
                              prefixIcon: Icons.lock_outline,
                              hintText: '2233',
                              suffix: IconButton(
                                icon: Icon(obscurePin ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 20),
                                onPressed: () => setDlg(() => obscurePin = !obscurePin),
                              ),
                            ),
                          ),
                          _modalHelper('Berikan 4 angka PIN ini ke staf untuk login pertama kali'),

                          if (errorMsg != null) ...[
                            const SizedBox(height: 10),
                            Text(errorMsg!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                          ],
                          const SizedBox(height: 16),

                          SizedBox(
                            height: 46,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _greenPrimary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              onPressed: () {
                                final nama = namaCtrl.text.trim();
                                final username = usernameCtrl.text.trim().toLowerCase();
                                final pin = pinCtrl.text.trim();

                                if (nama.length < 3) {
                                  setDlg(() => errorMsg = 'Nama lengkap minimal 3 huruf.');
                                  return;
                                }
                                if (username.length < 3) {
                                  setDlg(() => errorMsg = 'Username minimal 3 karakter tanpa spasi.');
                                  return;
                                }
                                if (AppState.isUsernameSudahDipakai(username)) {
                                  setDlg(() => errorMsg = 'Username "$username" sudah terdaftar.');
                                  return;
                                }
                                if (pin.length != 4) {
                                  setDlg(() => errorMsg = 'PIN awal wajib terdiri dari 4 angka.');
                                  return;
                                }

                                setState(() {
                                  if (isRoleOwner) {
                                    AppState.daftarPemilik.add(
                                      OwnerAccount(
                                        username: username,
                                        nama: nama,
                                        noWa: '-',
                                        pin: pin,
                                        sudahAktivasi: true,
                                      ),
                                    );
                                  } else {
                                    final newId = 'STF-${(AppState.daftarStaf.length + 1).toString().padLeft(2, '0')}';
                                    AppState.daftarStaf.add(
                                      StaffMember(
                                        id: newId,
                                        username: username,
                                        nama: nama,
                                        peran: 'Staf Dapur',
                                        pin: pin,
                                        aktif: true,
                                      ),
                                    );
                                  }
                                });

                                Navigator.pop(ctx);
                                _showSnack('Akun baru "$nama" (@$username) berhasil dibuat!');
                              },
                              icon: const Icon(Icons.person_add_alt_1, size: 18),
                              label: const Text(
                                'Buat Akun Staf',
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // Dialog Ubah Master Code
  void _tampilkanDialogUbahMasterCode() {
    final codeCtrl = TextEditingController(text: AppState.masterCode);
    String? errorMsg;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDlg) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Ubah Master Code', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: codeCtrl,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Kode Pemulihan Baru',
                  hintText: 'Contoh: WP-2026',
                  border: OutlineInputBorder(),
                ),
              ),
              if (errorMsg != null) ...[
                const SizedBox(height: 8),
                Text(errorMsg!, style: const TextStyle(color: Colors.red, fontSize: 12)),
              ],
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: _greenPrimary, foregroundColor: Colors.white),
              onPressed: () {
                final val = codeCtrl.text.trim().toUpperCase();
                if (val.length < 4) {
                  setDlg(() => errorMsg = 'Master Code minimal 4 karakter.');
                  return;
                }
                setState(() => AppState.masterCode = val);
                Navigator.pop(ctx);
                _showSnack('Master Code diperbarui menjadi $val.');
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // TAB 1 ASISTEN DAPUR: DASHBOARD DAPUR (TANPA SAKLAR WARUNG BUKA)
  // ===========================================================================
  Widget _buildTabAntreanMasakAsisten() {
    final int jumlahMasuk = AppState.daftarPesanan
        .where((p) => p.status == 'Menunggu Verifikasi QRIS' || p.status == 'Diterima')
        .length;
    final int jumlahLagiDibuat = AppState.daftarPesanan
        .where((p) => p.status == 'Diproses Dapur')
        .length;
    final int jumlahSelesai = AppState.daftarPesanan
        .where((p) => p.status == 'Selesai')
        .length;

    final List<Pesanan> pesananAktif = AppState.daftarPesanan
        .where((p) => p.status != 'Selesai' && p.status != 'Dibatalkan')
        .toList();

    return Column(
      children: [
        // Header Hijau Dashboard Dapur & Logout
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          color: _greenPrimary,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Dashboard Dapur - Warung Pojok',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Hari ini • $jumlahSelesai Pesanan Selesai',
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: _logout,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.logout, color: Colors.white, size: 16),
                ),
              ),
            ],
          ),
        ),

        // Isi Scrollable
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 3 Kartu Ringkasan: Masuk | Lagi Dibuat | Selesai
                Row(
                  children: [
                    Expanded(
                      child: _buildRingkasanDapurCard(
                        label: 'Masuk',
                        count: jumlahMasuk,
                        bgColor: const Color(0xFFE3EFFD),
                        textColor: const Color(0xFF1D4ED8),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildRingkasanDapurCard(
                        label: 'Lagi Dibuat',
                        count: jumlahLagiDibuat,
                        bgColor: const Color(0xFFFEECE2),
                        textColor: const Color(0xFFC2410C),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildRingkasanDapurCard(
                        label: 'Selesai',
                        count: jumlahSelesai,
                        bgColor: const Color(0xFFDCFCE7),
                        textColor: const Color(0xFF15803D),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Judul Bagian: Pesanan Aktif (N)
                Text(
                  'Pesanan Aktif (${pesananAktif.length})',
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 12),

                if (pesananAktif.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _greenBorder),
                    ),
                    child: const Column(
                      children: [
                        Icon(Icons.soup_kitchen_outlined, size: 42, color: Colors.black26),
                        SizedBox(height: 8),
                        Text(
                          'Belum ada pesanan aktif saat ini.',
                          style: TextStyle(color: Colors.black54, fontSize: 13.5),
                        ),
                      ],
                    ),
                  )
                else
                  ...pesananAktif.map(_buildKartuPesananAsisten),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRingkasanDapurCard({
    required String label,
    required int count,
    required Color bgColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF374151),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Text(
            '$count',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKartuPesananAsisten(Pesanan p) {
    final bool isDiproses = p.status == 'Diproses Dapur';
    final bool isDiterima = p.status == 'Diterima';

    final String labelBadge = isDiproses
        ? 'Lagi Dibuat'
        : (isDiterima ? 'Diterima' : 'Baru Masuk');
    final Color bgBadge = isDiproses
        ? const Color(0xFFFEECE2)
        : (isDiterima ? _greenTint : const Color(0xFFE3EFFD));
    final Color fgBadge = isDiproses
        ? const Color(0xFFC2410C)
        : (isDiterima ? _greenPrimary : const Color(0xFF1D4ED8));

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDiproses ? _greenPrimary : const Color(0xFFE5E7EB),
          width: isDiproses ? 1.6 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header ID + Nama + Badge Status
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${p.id} • ${p.namaPelanggan}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15.5,
                        color: Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.chat_bubble_outline, size: 13, color: Colors.black54),
                        const SizedBox(width: 5),
                        Text(
                          '${p.noWa} • ${p.waktu}',
                          style: const TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: bgBadge,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  labelBadge,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: fgBadge,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 22, color: Color(0xFFE5E7EB)),

          // Rincian Menu + Topping + Catatan
          ...p.items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${item.jumlah}x',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: Color(0xFF111827),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.namaProduk,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                color: Color(0xFF1F2937),
                              ),
                            ),
                            if (item.rincianItem != null)
                              ...item.rincianItem!.map(
                                (r) => Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Text(
                                    r,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontStyle: FontStyle.italic,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        formatRupiah(item.hargaSatuan * item.jumlah),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: _greenPrimary,
                        ),
                      ),
                    ],
                  ),
                  if (item.catatan != null && item.catatan!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Catatan: ${item.catatan}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Kotak Info Driver Ojol (jika ada)
          if (p.infoKurir != null) ...[
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _greenBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _greenBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3EFFD),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.two_wheeler, size: 14, color: Color(0xFF1D4ED8)),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            p.infoKurir!,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1E3A8A),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (p.platKurir != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Plat Nomor: ${p.platKurir}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                  ],
                  if (p.catatanKurir != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      p.catatanKurir!,
                      style: const TextStyle(fontSize: 11.5, color: Colors.black54),
                    ),
                  ],
                ],
              ),
            ),
          ],

          const SizedBox(height: 14),

          // 3 Tombol Status Dapur: Diterima | Lagi Dibuat | Selesai
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: isDiterima ? _greenTint : Colors.white,
                      foregroundColor: isDiterima ? _greenDark : const Color(0xFF374151),
                      side: BorderSide(
                        color: isDiterima ? _greenPrimary : const Color(0xFFD1D5DB),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                    onPressed: () {
                      setState(() => p.status = 'Diterima');
                      AppState.simpanPesananKeFirestore(p);
                      _showSnack('Status ${p.id} diubah ke Diterima.');
                    },
                    child: const Text(
                      'Diterima',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDiproses
                          ? const Color(0xFFF97316)
                          : const Color(0xFF9CA3AF),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                    onPressed: () {
                      setState(() => p.status = 'Diproses Dapur');
                      AppState.simpanPesananKeFirestore(p);
                      _showSnack('Status ${p.id} diubah ke Lagi Dibuat.');
                    },
                    icon: const Icon(Icons.soup_kitchen_outlined, size: 15),
                    label: const Text(
                      'Lagi Dibuat',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _greenPrimary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                    onPressed: () {
                      setState(() => p.status = 'Selesai');
                      AppState.simpanPesananKeFirestore(p);
                      _showSnack('Pesanan ${p.id} ditandai Selesai!');
                    },
                    icon: const Icon(Icons.check, size: 15),
                    label: const Text(
                      'Selesai',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // HELPER WIDGETS MODAL
  // ===========================================================================
  Widget _modalLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF1F2937)),
      ),
    );
  }

  Widget _modalHelper(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Text(text, style: const TextStyle(fontSize: 11.5, color: Colors.black54)),
    );
  }

  InputDecoration _modalInputDeco({
    required IconData prefixIcon,
    String? hintText,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: Colors.black38),
      counterText: '',
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      prefixIcon: Icon(prefixIcon, size: 19, color: Colors.black54),
      suffixIcon: suffix,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _greenPrimary, width: 1.6),
      ),
    );
  }

  void _showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : _greenPrimary,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}