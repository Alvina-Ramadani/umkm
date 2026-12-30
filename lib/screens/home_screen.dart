import 'dart:convert';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_state.dart';
import '../models/produk.dart';
import '../services/prefs_service.dart';
import '../services/produk_repository.dart';
import 'detail_screen.dart';
import 'cart_screen.dart';
import 'menu_screen.dart';
import 'my_orders_screen.dart';
import 'account_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  final String namaUser;
  final String noWaUser;
  const HomeScreen({super.key, required this.namaUser, this.noWaUser = '-'});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  int _currentIndex = 0;
  List<CartItem> keranjang = [];
  String _searchQueryForMenu = "";
  String _selectedCategoryForMenu = "Semua";
  bool _modeOffline = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    AppState.muatFavoritDariLokal(widget.noWaUser).then((_) {
      if (mounted) setState(() {});
    });
    _muatKeranjang();
    _muatStatusOffline();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Catat waktu terakhir aktif saat aplikasi keluar ke background / ditutup
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      PrefsService.simpanWaktuAktif();
    } else if (state == AppLifecycleState.resumed) {
      // Cek ulang jaringan saat aplikasi kembali dibuka
      _muatStatusOffline();
    }
  }

  String get _keyKeranjang =>
      'warjok_keranjang_${AppState.normalisasiNoWa(widget.noWaUser)}';

  Future<void> _simpanKeranjang() async {
    final data = keranjang
        .map((item) => {
              'namaProduk': item.produk.nama,
              'jumlah': item.jumlah,
              'metode': item.metode,
              'varian': item.varian,
            })
        .toList();

    // Simpan ke memori lokal (agar tidak hilang meski offline/keluar)
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyKeranjang, jsonEncode(data));

    // Sinkronkan juga ke Cloud Firestore
    final noWaKey = AppState.normalisasiNoWa(widget.noWaUser);
    if (noWaKey.isNotEmpty) {
      try {
        await FirebaseFirestore.instance
            .collection('keranjang')
            .doc(noWaKey)
            .set({'item': data, 'updatedAt': FieldValue.serverTimestamp()});
      } catch (_) {}
    }
  }

  Future<void> _muatKeranjang() async {
    List<dynamic>? decoded;

    // 1. Muat cepat dari SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_keyKeranjang);
    if (jsonStr != null && jsonStr.isNotEmpty) {
      decoded = jsonDecode(jsonStr);
    }

    // 2. Jika online, cek data terbaru dari Firestore
    final noWaKey = AppState.normalisasiNoWa(widget.noWaUser);
    if (noWaKey.isNotEmpty) {
      try {
        final doc = await FirebaseFirestore.instance
            .collection('keranjang')
            .doc(noWaKey)
            .get();
        if (doc.exists && doc.data()?['item'] != null) {
          decoded = doc.data()!['item'] as List<dynamic>;
        }
      } catch (_) {}
    }

    if (decoded == null || !mounted) return;

    final List<CartItem> hasilMuat = [];
    for (final raw in decoded) {
      final map = Map<String, dynamic>.from(raw);
      final nama = map['namaProduk']?.toString() ?? '';
      final cocok = daftarProduk.where(
        (p) => p.nama.toLowerCase() == nama.toLowerCase(),
      );
      if (cocok.isNotEmpty) {
        hasilMuat.add(
          CartItem(
            produk: cocok.first,
            jumlah: map['jumlah'] ?? 1,
            metode: map['metode'],
            varian: map['varian'],
          ),
        );
      }
    }

    setState(() {
      keranjang = hasilMuat;
    });
  }

  Future<void> _muatStatusOffline() async {
    bool adaInternet = false;
    try {
      // Cek koneksi internet langsung ke DNS
      final hasil = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 3));
      adaInternet = hasil.isNotEmpty && hasil[0].rawAddress.isNotEmpty;
    } catch (_) {
      adaInternet = false;
    }

    if (!mounted) return;
    setState(() {
      _modeOffline = !adaInternet; // true hanya jika tidak ada internet / mode pesawat
    });

    // Kalau sedang online, tetap refresh data repository di belakang layar
    if (adaInternet) {
      try {
        await ProdukRepository.ambilProduk();
      } catch (_) {
        // Biarkan _modeOffline tetap false karena jaringan sebenarnya aktif
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Produk> semuaMenu = daftarProduk;
    int totalBestSeller = semuaMenu.where((p) => p.isBestSeller).length;
    int totalMakanan = semuaMenu.where((p) => p.kategori == 'Makanan').length;
    int totalMinuman = semuaMenu.where((p) => p.kategori == 'Minuman').length;
    int totalItemDiKeranjang =
        keranjang.fold(0, (sum, item) => sum + item.jumlah);
    final List<Produk> menuFavorit =
        semuaMenu.where((p) => AppState.isFavorit(p.nama)).toList();

    Widget homeBody = RefreshIndicator(
      color: const Color(0xFF2E7D32),
      onRefresh: _muatStatusOffline,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner penanda mode offline (muncul hanya saat tidak ada internet / mode pesawat)
            if (_modeOffline)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 12),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.shade300),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.cloud_off, color: Colors.black87, size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Mode offline: menampilkan data tersimpan',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (!AppState.isWarungBuka)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline,
                        color: Colors.red.shade700, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Warung sedang TUTUP sementara. Anda tetap dapat melihat katalog menu.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.red.shade800,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    'assets/images/warjok_icon.jpg',
                    width: 46,
                    height: 46,
                    fit: BoxFit.cover,
                    errorBuilder: (c, o, s) => Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2E7D32),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.fastfood_rounded,
                          color: Colors.white, size: 24),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Warung Pojok',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      Text(
                        'Pedasnya Nampol, Minumannya Bikin Segar!',
                        style: TextStyle(
                            color: Color(0xFF1B5E20),
                            fontSize: 11,
                            fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              onChanged: (value) {
                setState(() {
                  _searchQueryForMenu = value;
                  _selectedCategoryForMenu = "Semua";
                  _currentIndex = 1;
                });
              },
              decoration: InputDecoration(
                hintText: 'Cari menu favoritmu di sini...',
                prefixIcon: const Icon(Icons.search, color: Color(0xFF2E7D32)),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatBox(Icons.star, "$totalBestSeller\nBest Seller", () {
                  setState(() {
                    _searchQueryForMenu = "";
                    _selectedCategoryForMenu = "Best Seller";
                    _currentIndex = 1;
                  });
                }),
                _buildStatBox(Icons.restaurant, "$totalMakanan\nMakanan", () {
                  setState(() {
                    _searchQueryForMenu = "";
                    _selectedCategoryForMenu = "Makanan";
                    _currentIndex = 1;
                  });
                }),
                _buildStatBox(Icons.local_cafe, "$totalMinuman\nMinuman", () {
                  setState(() {
                    _searchQueryForMenu = "";
                    _selectedCategoryForMenu = "Minuman";
                    _currentIndex = 1;
                  });
                }),
              ],
            ),
            // Bagian Menu Favoritmu (muncul otomatis jika ada yang di-Love)
            if (menuFavorit.isNotEmpty) ...[
              const SizedBox(height: 20),
              Row(
                children: [
                  const Icon(Icons.favorite, color: Colors.redAccent, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    'Menu Favoritmu (${menuFavorit.length})',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 200,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: menuFavorit.map((produk) {
                    return _buildCardProdukHorizontal(produk);
                  }).toList(),
                ),
              ),
            ],
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Menu Best Seller',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                TextButton(
                  onPressed: () => setState(() {
                    _selectedCategoryForMenu = "Best Seller";
                    _currentIndex = 1;
                  }),
                  child: const Text('Lihat Semua >',
                      style: TextStyle(color: Color(0xFF2E7D32))),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 200,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: semuaMenu.where((p) => p.isBestSeller).map((produk) {
                  return _buildCardProdukHorizontal(produk);
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Rekomendasi Spesial Buat Kamu',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            SizedBox(
              height: 200,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: semuaMenu.where((p) => !p.isBestSeller).map((produk) {
                  return _buildCardProdukHorizontal(produk);
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );

    final List<Widget> pages = [
      homeBody,
      MenuScreen(
        key: ValueKey('$_searchQueryForMenu-$_selectedCategoryForMenu'),
        initialSearch: _searchQueryForMenu,
        initialKategori: _selectedCategoryForMenu,
        isOffline: _modeOffline,
        onTambahKeranjang: (item) {
          setState(() {
            int index = keranjang.indexWhere((element) =>
                element.produk.nama == item.produk.nama &&
                element.metode == item.metode &&
                element.varian == item.varian);
            if (index != -1) {
              keranjang[index].jumlah += item.jumlah;
            } else {
              keranjang.add(item);
            }
          });
          _simpanKeranjang();
          _tampilkanNotif(item.produk.nama);
        },
      ),
      MyOrdersScreen(
        namaUser: widget.namaUser,
        onPesanLagi: (pesanan) {
          int ditambahkan = 0;
          setState(() {
            for (final pItem in pesanan.items) {
              final produkCocok = daftarProduk.where(
                (p) =>
                    p.tersedia &&
                    p.nama.toLowerCase() == pItem.namaProduk.toLowerCase(),
              );
              if (produkCocok.isNotEmpty) {
                final produk = produkCocok.first;
                final idx = keranjang.indexWhere(
                  (k) => k.produk.nama == produk.nama,
                );
                if (idx != -1) {
                  keranjang[idx].jumlah += pItem.jumlah;
                } else {
                  keranjang.add(
                    CartItem(produk: produk, jumlah: pItem.jumlah),
                  );
                }
                ditambahkan++;
              }
            }
          });
          _simpanKeranjang();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                ditambahkan > 0
                    ? '$ditambahkan menu dari pesanan ${pesanan.id} masuk ke keranjang!'
                    : 'Menu sudah tidak tersedia di katalog.',
              ),
              backgroundColor: const Color(0xFF2E7D32),
            ),
          );
        },
      ),
      AccountScreen(
        namaUser: widget.namaUser,
        noWaUser: widget.noWaUser,
        onTambahKeranjang: (item) {
          setState(() {
            int index = keranjang.indexWhere((element) =>
                element.produk.nama == item.produk.nama &&
                element.metode == item.metode &&
                element.varian == item.varian);
            if (index != -1) {
              keranjang[index].jumlah += item.jumlah;
            } else {
              keranjang.add(item);
            }
          });
          _simpanKeranjang();
          _tampilkanNotif(item.produk.nama);
        },
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _currentIndex == 0
              ? 'Warung Pojok'
              : _currentIndex == 1
                  ? 'Menu Warung Pojok'
                  : _currentIndex == 2
                      ? 'Pesanan Saya'
                      : 'Akun Saya',
        ),
        actions: [
          Tooltip(
            message: 'Keranjang Belanja',
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  icon: const Icon(Icons.shopping_cart),
                  onPressed: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CartScreen(
                          keranjang: keranjang,
                          namaUser: widget.namaUser,
                          noWaUser: widget.noWaUser,
                          isOffline: _modeOffline,
                        ),
                      ),
                    );
                    if (result != null && result is List<CartItem>) {
                      setState(() {
                        keranjang = result;
                      });
                      _simpanKeranjang();
                    }
                  },
                ),
                if (totalItemDiKeranjang > 0)
                  Positioned(
                    right: 6,
                    top: 6,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                          color: Colors.amber, shape: BoxShape.circle),
                      constraints:
                          const BoxConstraints(minWidth: 16, minHeight: 16),
                      child: Text(
                        '$totalItemDiKeranjang',
                        style: const TextStyle(
                            color: Colors.black,
                            fontSize: 9,
                            fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar',
            onPressed: () async {
              AppState.resetFavoritDiMemori();
              await PrefsService.hapusNama();
              if (!context.mounted) return;
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        selectedItemColor: const Color(0xFF2E7D32),
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() {
          if (index == 1) {
            _searchQueryForMenu = "";
            _selectedCategoryForMenu = "Semua";
          }
          _currentIndex = index;
        }),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.restaurant_menu), label: 'Menu'),
          BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long), label: 'Pesanan'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline), label: 'Akun'),
        ],
      ),
    );
  }

  Widget _buildStatBox(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 105,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
                color: const Color(0xFF2E7D32).withOpacity(0.1),
                blurRadius: 6,
                offset: const Offset(0, 3))
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: const Color(0xFF2E7D32), size: 20),
            const SizedBox(width: 4),
            Text(label,
                style:
                    const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildCardProdukHorizontal(Produk produk) {
    final bool isFav = AppState.isFavorit(produk.nama);

    return Container(
      width: 150,
      margin: const EdgeInsets.only(right: 12),
      child: InkWell(
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailScreen(
                produk: produk,
                namaUser: widget.namaUser,
                noWaUser: widget.noWaUser,
                isOffline: _modeOffline,
              ),
            ),
          );
          if (mounted) {
            setState(
                () {}); // Refresh status Love saat kembali dari DetailScreen
          }
          if (result != null && result is CartItem) {
            setState(() {
              int index = keranjang.indexWhere((element) =>
                  element.produk.nama == result.produk.nama &&
                  element.metode == result.metode &&
                  element.varian == result.varian);
              if (index != -1) {
                keranjang[index].jumlah += result.jumlah;
              } else {
                keranjang.add(result);
              }
            });
            _simpanKeranjang();
            _tampilkanNotif(result.produk.nama);
          }
        },
        child: Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(12)),
                    child: _modeOffline
                        ? Container(
                            height: 100,
                            width: double.infinity,
                            color: Colors.grey.shade200,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.wifi_off_rounded,
                                  color: Colors.grey.shade500,
                                  size: 30,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Offline',
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : Image.asset(
                            produk.imagePath,
                            height: 100,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (c, o, s) => Container(
                              height: 100,
                              color: const Color(0xFFC8E6C9),
                              child: const Icon(Icons.fastfood_rounded,
                                  color: Color(0xFF2E7D32), size: 40),
                            ),
                          ),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: GestureDetector(
                      onTap: () async {
                        await AppState.toggleFavorit(produk.nama);
                        setState(() {});
                      },
                      child: CircleAvatar(
                        radius: 14,
                        backgroundColor: Colors.white.withOpacity(0.9),
                        child: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          color: isFav ? Colors.redAccent : Colors.grey,
                          size: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(produk.nama,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 13),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(formatRupiah(produk.harga),
                        style: const TextStyle(
                            color: Color(0xFF2E7D32),
                            fontWeight: FontWeight.bold,
                            fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _tampilkanNotif(String namaProduk) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"$namaProduk" berhasil dimasukkan ke keranjang!'),
        backgroundColor: const Color(0xFF2E7D32),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}