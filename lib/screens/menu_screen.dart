import 'package:flutter/material.dart';
import '../models/app_state.dart';
import '../models/produk.dart';
import 'detail_screen.dart';

class MenuScreen extends StatefulWidget {
  final Function(CartItem) onTambahKeranjang;
  final String initialSearch;
  final String initialKategori;
  final bool isOffline;

  const MenuScreen({
    super.key,
    required this.onTambahKeranjang,
    this.initialSearch = "",
    this.initialKategori = "Semua",
    this.isOffline = false,
  });

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  late String _kategoriFilter;
  late TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _kategoriFilter = widget.initialKategori;
    _searchController = TextEditingController(text: widget.initialSearch);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String query = _searchController.text;
    List<Produk> listTampil = daftarProduk.where((p) {
      bool matchKat = _kategoriFilter == "Semua"
          ? true
          : _kategoriFilter == "Best Seller"
              ? p.isBestSeller
              : _kategoriFilter == "Favorit"
                  ? AppState.isFavorit(p.nama)
                  : p.kategori == _kategoriFilter;
      bool matchSearch = p.nama.toLowerCase().contains(query.toLowerCase());
      return matchKat && matchSearch;
    }).toList();

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Cari menu favoritmu di sini...',
                prefixIcon: const Icon(Icons.search, color: Color(0xFF2E7D32)),
                suffixIcon: query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () =>
                            setState(() => _searchController.clear()),
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children:
                    ["Semua", "Favorit", "Best Seller", "Makanan", "Minuman"]
                        .map((kat) {
                  bool isSelected = _kategoriFilter == kat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(kat),
                      selected: isSelected,
                      selectedColor: const Color(0xFF2E7D32),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                      ),
                      onSelected: (val) =>
                          setState(() => _kategoriFilter = kat),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Total Menu: ${listTampil.length}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
            ),
          ),
          Expanded(
            child: listTampil.isEmpty
                ? Center(
                    child: Text(
                      _kategoriFilter == "Favorit"
                          ? 'Belum ada menu favorit.\nTap ikon hati pada menu yang kamu suka!'
                          : 'Menu tidak ditemukan.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  )
                : GridView.builder(
                    physics: widget.isOffline
                        ? const NeverScrollableScrollPhysics()
                        : const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.75,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: listTampil.length,
                    itemBuilder: (context, index) {
                      final produk = listTampil[index];
                      final bool isFav = AppState.isFavorit(produk.nama);

                      return InkWell(
                        onTap: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DetailScreen(
                                produk: produk,
                                isOffline: widget.isOffline,
                              ),
                            ),
                          );
                          if (mounted) {
                            setState(() {}); // Refresh ikon Love dari DetailScreen
                          }
                          if (result != null && result is CartItem) {
                            widget.onTambahKeranjang(result);
                          }
                        },
                        child: Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(12),
                                      ),
                                      child: widget.isOffline
                                          ? Container(
                                              width: double.infinity,
                                              height: double.infinity,
                                              color: Colors.grey.shade200,
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    Icons.wifi_off_rounded,
                                                    color: Colors.grey.shade500,
                                                    size: 32,
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    'Offline',
                                                    style: TextStyle(
                                                      color:
                                                          Colors.grey.shade600,
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            )
                                          : Image.asset(
                                              produk.imagePath,
                                              width: double.infinity,
                                              height: double.infinity,
                                              fit: BoxFit.cover,
                                              errorBuilder: (c, o, s) =>
                                                  Container(
                                                width: double.infinity,
                                                color: const Color(0xFFC8E6C9),
                                                child: const Icon(
                                                  Icons.fastfood_rounded,
                                                  color: Color(0xFF2E7D32),
                                                  size: 40,
                                                ),
                                              ),
                                            ),
                                    ),
                                    Positioned(
                                      top: 6,
                                      right: 6,
                                      child: GestureDetector(
                                        onTap: () async {
                                          await AppState.toggleFavorit(
                                              produk.nama);
                                          setState(() {});
                                        },
                                        child: CircleAvatar(
                                          radius: 14,
                                          backgroundColor:
                                              Colors.white.withOpacity(0.9),
                                          child: Icon(
                                            isFav
                                                ? Icons.favorite
                                                : Icons.favorite_border,
                                            color: isFav
                                                ? Colors.redAccent
                                                : Colors.grey,
                                            size: 16,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      produk.nama,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      formatRupiah(produk.harga),
                                      style: const TextStyle(
                                        color: Color(0xFF2E7D32),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Icon(
                                          produk.tersedia
                                              ? Icons.check_circle
                                              : Icons.cancel,
                                          size: 12,
                                          color: produk.tersedia
                                              ? const Color(0xFF2E7D32)
                                              : Colors.red,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          produk.tersedia
                                              ? 'Tersedia'
                                              : 'Habis',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: produk.tersedia
                                                ? Colors.grey
                                                : Colors.red,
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
                  ),
          ),
        ],
      ),
    );
  }
}