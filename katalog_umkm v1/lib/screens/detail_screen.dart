import 'package:flutter/material.dart';
import '../models/app_state.dart';
import '../models/produk.dart';

class DetailScreen extends StatefulWidget {
  final Produk produk;
  final String namaUser;
  final String noWaUser;

  const DetailScreen({
    super.key,
    required this.produk,
    this.namaUser = 'Pelanggan',
    this.noWaUser = '-',
  });

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  static const Color _hijau = Color(0xFF2E7D32);
  static const Color _hijauMuda = Color(0xFFE8F5E9);

  int _jumlah = 1;
  String? _selectedMetode;
  String? _selectedVarian;
  final Set<String> _toppingTerpilihIds = {};

  @override
  void initState() {
    super.initState();
    if (widget.produk.pilihanMetode != null &&
        widget.produk.pilihanMetode!.isNotEmpty) {
      _selectedMetode = widget.produk.pilihanMetode![0];
    }
    if (widget.produk.pilihanVarian != null &&
        widget.produk.pilihanVarian!.isNotEmpty) {
      _selectedVarian = widget.produk.pilihanVarian![0];
    }
  }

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

  void _tambahKeKeranjang(List<MenuStokItem> toppingTersedia) {
    final toppingDipilih = toppingTersedia
        .where((t) => _toppingTerpilihIds.contains(t.id))
        .toList();

    final int totalHargaTopping =
        toppingDipilih.fold<int>(0, (sum, item) => sum + item.harga);
    final int hargaSatuanFinal = widget.produk.harga + totalHargaTopping;

    final List<String> infoVarian = [
      if (_selectedVarian != null && _selectedVarian!.isNotEmpty)
        _selectedVarian!,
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
      jumlah: _jumlah,
      metode: _selectedMetode,
      varian: infoVarian.isNotEmpty ? infoVarian.join(' • ') : null,
    );

    Navigator.pop(context, newItem);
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

  @override
  Widget build(BuildContext context) {
    final List<MenuStokItem> toppingTersedia = _daftarToppingTersedia;
    final int totalHargaTopping = toppingTersedia
        .where((t) => _toppingTerpilihIds.contains(t.id))
        .fold<int>(0, (sum, t) => sum + t.harga);
    final int totalHarga = (widget.produk.harga + totalHargaTopping) * _jumlah;

    final String favKey = widget.produk.nama;
    final bool isFav = AppState.isFavorit(favKey);
    final bool bisaPesan = AppState.isWarungBuka && widget.produk.tersedia;

    return Scaffold(
      backgroundColor: const Color(0xFF1F2937),
      body: Stack(
        children: [
          // Latar Belakang Gambar Produk Redup + Header Atas
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 240,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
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
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.60),
                        Colors.black.withOpacity(0.42),
                      ],
                    ),
                  ),
                ),
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.only(top: 11),
                          child: Text(
                            'Warung Pojok',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Spacer(),
                        IconButton(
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
                            isFav ? Icons.favorite : Icons.favorite_border,
                            color: isFav ? Colors.redAccent : Colors.white,
                            size: 25,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Sheet Putih Membulat sesuai Mockup
          Positioned.fill(
            top: 170,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 14,
                    offset: Offset(0, -3),
                  ),
                ],
              ),
              child: Column(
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
                            onTap: () => Navigator.pop(context),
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
                  Expanded(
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
                                      _selectedVarian != null
                                          ? '- $_selectedVarian'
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
                                  selected: _selectedMetode == metode,
                                  onTap: () =>
                                      setState(() => _selectedMetode = metode),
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
                                  selected: _selectedVarian == varItem,
                                  onTap: () =>
                                      setState(() => _selectedVarian = varItem),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 22),
                          ],

                          // Tambah Topping (Opsional) - Dinamis dari AppState.daftarStok yang Tersedia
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
                                  _toppingTerpilihIds.contains(topping.id);
                              return InkWell(
                                onTap: () {
                                  setState(() {
                                    if (checked) {
                                      _toppingTerpilihIds.remove(topping.id);
                                    } else {
                                      _toppingTerpilihIds.add(topping.id);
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

                  // Bottom Bar: Counter (- 1 +) & Tombol Tambah ke Keranjang - Rp XX.XXX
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
                      child: Row(
                        children: [
                          // Stepper Pill: - 1 +
                          Container(
                            height: 46,
                            padding: const EdgeInsets.symmetric(horizontal: 6),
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
                                    if (_jumlah > 1) {
                                      setState(() => _jumlah--);
                                    }
                                  },
                                  borderRadius: BorderRadius.circular(20),
                                  child: const Padding(
                                    padding: EdgeInsets.all(8),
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
                                    '$_jumlah',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF111827),
                                    ),
                                  ),
                                ),
                                InkWell(
                                  onTap: () => setState(() => _jumlah++),
                                  borderRadius: BorderRadius.circular(20),
                                  child: const Padding(
                                    padding: EdgeInsets.all(8),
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
                          const SizedBox(width: 12),

                          // Tombol Tambah ke Keranjang - Harga Total
                          Expanded(
                            child: SizedBox(
                              height: 46,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: bisaPesan
                                      ? _hijau
                                      : const Color(0xFFA5D6A7),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                ),
                                onPressed: bisaPesan
                                    ? () => _tambahKeKeranjang(toppingTersedia)
                                    : null,
                                child: Text(
                                  !widget.produk.tersedia
                                      ? 'Stok Habis'
                                      : !AppState.isWarungBuka
                                          ? 'Warung Tutup'
                                          : 'Tambah ke Keranjang - ${formatRupiah(totalHarga)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.5,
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
            ),
          ),
        ],
      ),
    );
  }
}