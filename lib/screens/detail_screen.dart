import 'package:flutter/material.dart';
import '../models/app_state.dart';
import '../models/produk.dart';
import 'checkout_screen.dart';

class DetailScreen extends StatefulWidget {
  final Produk produk;
  final String namaUser;
  final String noWaUser;
  final bool isOffline;

  const DetailScreen({
    super.key,
    required this.produk,
    this.namaUser = 'Pelanggan',
    this.noWaUser = '-',
    this.isOffline = false,
  });

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  static const Color _hijau = Color(0xFF2E7D32);
  static const Color _hijauMuda = Color(0xFFE8F5E9);

  // Ambil daftar topping tambahan yang sedang tersedia dari data Pemilik
  List<MenuStokItem> get _daftarToppingTersedia {
    if (widget.produk.kategori == 'Minuman') return [];
    return AppState.daftarStok.where((m) {
      if (!m.tersedia) return false;
      if (m.kategori != 'Topping Tambahan') return false;
      if (m.nama.toLowerCase() == widget.produk.nama.toLowerCase()) {
        return false;
      }
      final idUpper = m.id.toUpperCase();
      final namaLower = m.nama.toLowerCase();
      if (idUpper.startsWith('MNM-') ||
          namaLower.contains('air mineral') ||
          namaLower.contains('sanqua') ||
          namaLower.contains('le mineral') ||
          namaLower.contains('indomie')) {
        return false;
      }
      return true;
    }).toList();
  }

  Widget _buildPillOption({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? _hijau : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected ? _hijau : const Color(0xFFD1D5DB),
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[
              const Icon(Icons.check, size: 16, color: Colors.white),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? Colors.white : const Color(0xFF1F2937),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Bottom Sheet seperti gambar referensi (bisa untuk mode Keranjang atau Pesan Sekarang)
  void _tampilkanBottomSheetOpsi({required bool isModeKeranjang}) {
    final List<MenuStokItem> toppingTersedia = _daftarToppingTersedia;

    int jumlah = 1;
    String? selectedMetode = (widget.produk.pilihanMetode != null &&
            widget.produk.pilihanMetode!.isNotEmpty)
        ? widget.produk.pilihanMetode![0]
        : null;
    String? selectedVarian = (widget.produk.pilihanVarian != null &&
            widget.produk.pilihanVarian!.isNotEmpty)
        ? widget.produk.pilihanVarian![0]
        : null;
    final Set<String> toppingTerpilihIds = {};

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final int totalHargaTopping = toppingTersedia
                .where((t) => toppingTerpilihIds.contains(t.id))
                .fold<int>(0, (sum, t) => sum + t.harga);
            final int hargaSatuanFinal =
                widget.produk.harga + totalHargaTopping;
            final int totalHarga = hargaSatuanFinal * jumlah;

            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.85,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Handle Bar + Tombol Close (X)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 10, 0),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 42,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: InkWell(
                            onTap: () => Navigator.pop(sheetContext),
                            borderRadius: BorderRadius.circular(20),
                            child: const Padding(
                              padding: EdgeInsets.all(6),
                              child: Icon(
                                Icons.close,
                                size: 22,
                                color: Color(0xFF4B5563),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Konten Scrollable
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Ringkasan Produk: Thumbnail + Nama + Varian + Harga
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.asset(
                                  widget.produk.imagePath,
                                  width: 78,
                                  height: 78,
                                  fit: BoxFit.cover,
                                  errorBuilder: (c, o, s) => Container(
                                    width: 78,
                                    height: 78,
                                    color: _hijauMuda,
                                    child: const Icon(
                                      Icons.fastfood_rounded,
                                      size: 36,
                                      color: _hijau,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.produk.nama,
                                      style: const TextStyle(
                                        fontSize: 17.5,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF111827),
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      selectedVarian != null
                                          ? '- $selectedVarian'
                                          : widget.produk.deskripsi,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        color: Color(0xFF6B7280),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      formatRupiah(widget.produk.harga),
                                      style: const TextStyle(
                                        fontSize: 16.5,
                                        fontWeight: FontWeight.w800,
                                        color: _hijau,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Divider(height: 1, color: Color(0xFFE5E7EB)),
                          ),

                          // Pilih Metode (jika ada)
                          if (widget.produk.pilihanMetode != null &&
                              widget.produk.pilihanMetode!.isNotEmpty) ...[
                            RichText(
                              text: const TextSpan(
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF111827),
                                ),
                                children: [
                                  TextSpan(text: 'Pilih Metode '),
                                  TextSpan(
                                    text: '(Wajib)',
                                    style: TextStyle(color: _hijau),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children:
                                  widget.produk.pilihanMetode!.map((metode) {
                                return _buildPillOption(
                                  label: metode,
                                  selected: selectedMetode == metode,
                                  onTap: () => setSheetState(
                                      () => selectedMetode = metode),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 20),
                          ],

                          // Pilih Varian (Wajib)
                          if (widget.produk.pilihanVarian != null &&
                              widget.produk.pilihanVarian!.isNotEmpty) ...[
                            RichText(
                              text: const TextSpan(
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF111827),
                                ),
                                children: [
                                  TextSpan(text: 'Pilih Varian '),
                                  TextSpan(
                                    text: '(Wajib)',
                                    style: TextStyle(color: _hijau),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children:
                                  widget.produk.pilihanVarian!.map((varItem) {
                                return _buildPillOption(
                                  label: varItem,
                                  selected: selectedVarian == varItem,
                                  onTap: () => setSheetState(
                                      () => selectedVarian = varItem),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 22),
                          ],

                          // Tambah Topping (Opsional)
                          if (toppingTersedia.isNotEmpty) ...[
                            const Text(
                              'Tambah Topping (Opsional)',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF111827),
                              ),
                            ),
                            const SizedBox(height: 10),
                            ...toppingTersedia.map((topping) {
                              final bool checked =
                                  toppingTerpilihIds.contains(topping.id);
                              return InkWell(
                                onTap: () {
                                  setSheetState(() {
                                    if (checked) {
                                      toppingTerpilihIds.remove(topping.id);
                                    } else {
                                      toppingTerpilihIds.add(topping.id);
                                    }
                                  });
                                },
                                borderRadius: BorderRadius.circular(8),
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 9),
                                  child: Row(
                                    children: [
                                      AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 140),
                                        width: 22,
                                        height: 22,
                                        decoration: BoxDecoration(
                                          color:
                                              checked ? _hijau : Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          border: Border.all(
                                            color: checked
                                                ? _hijau
                                                : const Color(0xFFD1D5DB),
                                            width: 1.5,
                                          ),
                                        ),
                                        child: checked
                                            ? const Icon(
                                                Icons.check,
                                                size: 15,
                                                color: Colors.white,
                                              )
                                            : null,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          topping.nama,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                            color: Color(0xFF1F2937),
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '+${formatRupiah(topping.harga)}',
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF4B5563),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ],
                        ],
                      ),
                    ),
                  ),

                  // Bottom Bar di dalam Sheet: Counter (- 1 +) + 1 Tombol Sesuai Mode
                  SafeArea(
                    top: false,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        border: Border(
                          top: BorderSide(color: Color(0xFFE5E7EB)),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                height: 40,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: const Color(0xFFD1D5DB),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    InkWell(
                                      onTap: () {
                                        if (jumlah > 1) {
                                          setSheetState(() => jumlah--);
                                        }
                                      },
                                      borderRadius: BorderRadius.circular(20),
                                      child: const Padding(
                                        padding: EdgeInsets.all(6),
                                        child: Icon(
                                          Icons.remove,
                                          size: 18,
                                          color: Color(0xFF374151),
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                      child: Text(
                                        '$jumlah',
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF111827),
                                        ),
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () => setSheetState(() => jumlah++),
                                      borderRadius: BorderRadius.circular(20),
                                      child: const Padding(
                                        padding: EdgeInsets.all(6),
                                        child: Icon(
                                          Icons.add,
                                          size: 18,
                                          color: Color(0xFF374151),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                formatRupiah(totalHarga),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: _hijau,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            height: 46,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _hijau,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                              ),
                              onPressed: () {
                                final toppingDipilih = toppingTersedia
                                    .where((t) =>
                                        toppingTerpilihIds.contains(t.id))
                                    .toList();

                                if (isModeKeranjang) {
                                  final List<String> infoVarian = [
                                    if (selectedVarian != null &&
                                        selectedVarian!.isNotEmpty)
                                      selectedVarian!,
                                    if (toppingDipilih.isNotEmpty)
                                      '+ ${toppingDipilih.map((t) => t.nama).join(', ')}',
                                  ];

                                  final produkFinal = Produk(
                                    nama: widget.produk.nama,
                                    harga: hargaSatuanFinal,
                                    kategori: widget.produk.kategori,
                                    subKategori: widget.produk.subKategori,
                                    deskripsi: widget.produk.deskripsi,
                                    imagePath: widget.produk.imagePath,
                                    isBestSeller: widget.produk.isBestSeller,
                                    tersedia: widget.produk.tersedia,
                                    pilihanMetode: widget.produk.pilihanMetode,
                                    pilihanVarian: widget.produk.pilihanVarian,
                                  );

                                  final CartItem newItem = CartItem(
                                    produk: produkFinal,
                                    jumlah: jumlah,
                                    metode: selectedMetode,
                                    varian: infoVarian.isNotEmpty
                                        ? infoVarian.join(' • ')
                                        : null,
                                  );

                                  Navigator.pop(sheetContext); // tutup sheet
                                  Navigator.pop(context, newItem); // kembali + tambah ke keranjang
                                } else {
                                  final List<String> catatanParts = [
                                    if (selectedMetode != null &&
                                        selectedMetode!.isNotEmpty)
                                      selectedMetode!,
                                    if (selectedVarian != null &&
                                        selectedVarian!.isNotEmpty)
                                      selectedVarian!,
                                    if (toppingDipilih.isNotEmpty)
                                      '+ ${toppingDipilih.map((t) => t.nama).join(', ')}',
                                  ];

                                  final itemCheckout = PesananItem(
                                    namaProduk: widget.produk.nama,
                                    jumlah: jumlah,
                                    hargaSatuan: hargaSatuanFinal,
                                    catatan: catatanParts.isNotEmpty
                                        ? catatanParts.join(' • ')
                                        : null,
                                  );

                                  Navigator.pop(sheetContext); // tutup sheet
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => CheckoutScreen(
                                        items: [itemCheckout],
                                        subtotal: totalHarga,
                                        namaUser: widget.namaUser,
                                        noWaUser: widget.noWaUser,
                                      ),
                                    ),
                                  );
                                }
                              },
                              icon: Icon(
                                isModeKeranjang
                                    ? Icons.add_shopping_cart_rounded
                                    : Icons.shopping_bag_rounded,
                                size: 18,
                              ),
                              label: Text(
                                isModeKeranjang
                                    ? 'Tambah ke Keranjang'
                                    : 'Pesan Sekarang',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final String favKey = widget.produk.nama;
    final bool isFav = AppState.isFavorit(favKey);
    final bool bisaTambahKeranjang =
        !widget.isOffline && widget.produk.tersedia;
    final bool bisaPesan =
        !widget.isOffline && AppState.isWarungBuka && widget.produk.tersedia;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Bagian Atas: Gambar Menu + Tombol Back & Favorit
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 300,
                        child: widget.isOffline
                            ? Container(
                                color: Colors.grey.shade200,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.wifi_off_rounded,
                                      size: 56,
                                      color: Colors.grey.shade500,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Offline',
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : Image.asset(
                                widget.produk.imagePath,
                                fit: BoxFit.cover,
                                errorBuilder: (c, o, s) => Container(
                                  color: _hijauMuda,
                                  child: const Icon(
                                    Icons.fastfood_rounded,
                                    size: 80,
                                    color: _hijau,
                                  ),
                                ),
                              ),
                      ),
                      SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              CircleAvatar(
                                backgroundColor: Colors.black45,
                                child: IconButton(
                                  icon: const Icon(Icons.arrow_back,
                                      color: Colors.white),
                                  onPressed: () => Navigator.pop(context),
                                ),
                              ),
                              CircleAvatar(
                                backgroundColor: Colors.black45,
                                child: IconButton(
                                  tooltip: isFav
                                      ? 'Hapus dari Favorit'
                                      : 'Tambah ke Favorit',
                                  onPressed: () async {
                                    await AppState.toggleFavorit(favKey);
                                    setState(() {});
                                    if (!mounted) return;
                                    final disukai = AppState.isFavorit(favKey);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          disukai
                                              ? '${widget.produk.nama} ditambahkan ke favorit!'
                                              : '${widget.produk.nama} dihapus dari favorit.',
                                        ),
                                        backgroundColor: disukai
                                            ? Colors.red.shade600
                                            : Colors.grey.shade700,
                                        duration: const Duration(seconds: 1),
                                      ),
                                    );
                                  },
                                  icon: Icon(
                                    isFav
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    color:
                                        isFav ? Colors.redAccent : Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Detail Menu: Nama, Harga, Status, Deskripsi
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                widget.produk.nama,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF111827),
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: widget.produk.tersedia
                                    ? _hijauMuda
                                    : Colors.red.shade50,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                widget.produk.tersedia ? 'Tersedia' : 'Habis',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: widget.produk.tersedia
                                      ? _hijau
                                      : Colors.red,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          formatRupiah(widget.produk.harga),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: _hijau,
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Divider(height: 1, color: Color(0xFFE5E7EB)),
                        ),
                        const Text(
                          'Deskripsi',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.produk.deskripsi,
                          style: const TextStyle(
                            fontSize: 14.5,
                            height: 1.5,
                            color: Color(0xFF4B5563),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bar Bawah: Ikon Keranjang (kiri) & Pesan Sekarang (kanan)
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Tombol Ikon Keranjang (Kiri)
                  SizedBox(
                    width: 52,
                    height: 48,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        foregroundColor: _hijau,
                        side: BorderSide(
                          color: bisaTambahKeranjang
                              ? _hijau
                              : Colors.grey.shade400,
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: bisaTambahKeranjang
                          ? () =>
                              _tampilkanBottomSheetOpsi(isModeKeranjang: true)
                          : null,
                      child: const Icon(
                        Icons.add_shopping_cart_rounded,
                        size: 22,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Tombol Pesan Sekarang (Kanan)
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              bisaPesan ? _hijau : const Color(0xFFA5D6A7),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        onPressed: widget.isOffline || !widget.produk.tersedia
                            ? null
                            : !AppState.isWarungBuka
                                ? () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Maaf, warungnya sedang tutup. Tidak bisa checkout, tapi masih bisa ditambahkan ke keranjang.',
                                        ),
                                        backgroundColor: Color(0xFFD32F2F),
                                        duration: Duration(seconds: 3),
                                      ),
                                    );
                                  }
                                : () => _tampilkanBottomSheetOpsi(
                                    isModeKeranjang: false),
                        child: Text(
                          widget.isOffline
                              ? 'Offline'
                              : !widget.produk.tersedia
                                  ? 'Stok Habis'
                                  : !AppState.isWarungBuka
                                      ? 'Warung Tutup'
                                      : 'Pesan Sekarang',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}