import 'package:flutter/material.dart';
import '../models/app_state.dart';
import '../models/produk.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  final List<CartItem> keranjang;
  final String namaUser;
  final String noWaUser;
  final bool isOffline;

  const CartScreen({
    super.key,
    required this.keranjang,
    this.namaUser = 'Pelanggan',
    this.noWaUser = '-',
    this.isOffline = false,
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late List<bool> _pilihItem;

  @override
  void initState() {
    super.initState();
    _pilihItem = List.generate(widget.keranjang.length, (index) => true);
  }

  bool get _isAllSelected =>
      _pilihItem.isNotEmpty && _pilihItem.every((element) => element);

  void _toggleSelectAll(bool? value) {
    setState(() {
      for (int i = 0; i < _pilihItem.length; i++) {
        _pilihItem[i] = value ?? false;
      }
    });
  }

  void _hapusItemTerpilih() {
    final bool adaYangDiconteng = _pilihItem.contains(true);
    if (!adaYangDiconteng) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih minimal 1 item yang ingin dihapus terlebih dahulu!'),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          title: const Text('Hapus Item Terpilih?'),
          content: const Text('Produk yang dicentang di keranjang akan dihapus.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                setState(() {
                  for (int i = widget.keranjang.length - 1; i >= 0; i--) {
                    if (_pilihItem[i]) {
                      widget.keranjang.removeAt(i);
                      _pilihItem.removeAt(i);
                    }
                  }
                });
                Navigator.pop(ctx);
                Navigator.pop(context, widget.keranjang);
              },
              child: const Text(
                'Ya, Hapus',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    double totalTerpilih = 0;
    bool adaItemDicentang = false;

    for (int i = 0; i < widget.keranjang.length; i++) {
      if (_pilihItem[i]) {
        totalTerpilih +=
            widget.keranjang[i].produk.harga * widget.keranjang[i].jumlah;
        adaItemDicentang = true;
      }
    }

    final bool bisaCheckout = !widget.isOffline &&
        widget.keranjang.isNotEmpty &&
        adaItemDicentang &&
        AppState.isWarungBuka;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.pop(context, widget.keranjang);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Keranjang Warung Pojok'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context, widget.keranjang),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              tooltip: 'Hapus Item Terpilih',
              onPressed: _hapusItemTerpilih,
            ),
          ],
        ),
        body: widget.keranjang.isEmpty
            ? const Center(
                child: Text(
                  'Keranjang masih kosong',
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
              )
            : Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    color: const Color(0xFFE8F5E9),
                    child: Row(
                      children: [
                        Checkbox(
                          activeColor: const Color(0xFF2E7D32),
                          value: _isAllSelected,
                          onChanged: _toggleSelectAll,
                        ),
                        const Text(
                          'Pilih Semua (Select All)',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: widget.keranjang.length,
                      itemBuilder: (context, index) {
                        final item = widget.keranjang[index];
                        final int subtotal =
                            (item.produk.harga * item.jumlah).toInt();

                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 8.0,
                              horizontal: 4.0,
                            ),
                            child: Row(
                              children: [
                                Checkbox(
                                  activeColor: const Color(0xFF2E7D32),
                                  value: _pilihItem[index],
                                  onChanged: (val) {
                                    setState(() {
                                      _pilihItem[index] = val ?? false;
                                    });
                                  },
                                ),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: widget.isOffline
                                      ? Container(
                                          width: 55,
                                          height: 55,
                                          color: Colors.grey.shade200,
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons.wifi_off_rounded,
                                                color: Colors.grey.shade500,
                                                size: 20,
                                              ),
                                              Text(
                                                'Offline',
                                                style: TextStyle(
                                                  color: Colors.grey.shade600,
                                                  fontSize: 8,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        )
                                      : Image.asset(
                                          item.produk.imagePath,
                                          width: 55,
                                          height: 55,
                                          fit: BoxFit.cover,
                                          errorBuilder: (c, o, s) => Container(
                                            width: 55,
                                            height: 55,
                                            color: const Color(0xFFC8E6C9),
                                            child: const Icon(
                                              Icons.fastfood_rounded,
                                              color: Color(0xFF2E7D32),
                                              size: 28,
                                            ),
                                          ),
                                        ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.produk.nama,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      if (item.metode != null)
                                        Text(
                                          'Metode: ${item.metode}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Color(0xFF2E7D32),
                                          ),
                                        ),
                                      if (item.varian != null)
                                        Text(
                                          'Varian: ${item.varian}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Color(0xFF2E7D32),
                                          ),
                                        ),
                                      const SizedBox(height: 2),
                                      Text(
                                        formatRupiah(item.produk.harga),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Subtotal: ${formatRupiah(subtotal)}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: Color(0xFF2E7D32),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    InkWell(
                                      onTap: () {
                                        if (item.jumlah > 1) {
                                          setState(() => item.jumlah--);
                                        }
                                      },
                                      child: const Padding(
                                        padding: EdgeInsets.all(4.0),
                                        child: Icon(
                                          Icons.remove_circle_outline,
                                          size: 18,
                                          color: Color(0xFF2E7D32),
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                      ),
                                      child: Text(
                                        '${item.jumlah}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () {
                                        setState(() => item.jumlah++);
                                      },
                                      child: const Padding(
                                        padding: EdgeInsets.all(4.0),
                                        child: Icon(
                                          Icons.add_circle_outline,
                                          size: 18,
                                          color: Color(0xFF2E7D32),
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
                    ),
                  ),
                  Container(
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Total Terpilih:'),
                            Text(
                              formatRupiah(totalTerpilih.toInt()),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2E7D32),
                              ),
                            ),
                          ],
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: bisaCheckout
                                ? const Color(0xFF2E7D32)
                                : const Color(0xFFA5D6A7),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: widget.isOffline ||
                                  widget.keranjang.isEmpty ||
                                  !adaItemDicentang
                              ? null
                              : !AppState.isWarungBuka
                                  ? () {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Maaf, warungnya sedang tutup. Tidak bisa checkout, tapi masih bisa disimpan di keranjang.',
                                          ),
                                          backgroundColor: Color(0xFFD32F2F),
                                          duration: Duration(seconds: 3),
                                        ),
                                      );
                                    }
                                  : () async {
                                      final List<PesananItem> itemsCheckout =
                                          [];
                                      for (int i = 0;
                                          i < widget.keranjang.length;
                                          i++) {
                                        if (_pilihItem[i]) {
                                          final c = widget.keranjang[i];
                                          final catatanParts = [
                                            if (c.metode != null) c.metode!,
                                            if (c.varian != null) c.varian!,
                                          ];
                                          itemsCheckout.add(
                                            PesananItem(
                                              namaProduk: c.produk.nama,
                                              jumlah: c.jumlah,
                                              hargaSatuan: c.produk.harga,
                                              catatan: catatanParts.isNotEmpty
                                                  ? catatanParts.join(' - ')
                                                  : null,
                                            ),
                                          );
                                        }
                                      }

                                      final sebelum =
                                          AppState.daftarPesanan.length;
                                      final dipilih = [
                                        for (int i = 0;
                                            i < widget.keranjang.length;
                                            i++)
                                          if (_pilihItem[i])
                                            widget.keranjang[i],
                                      ];
                                      await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => CheckoutScreen(
                                            items: itemsCheckout,
                                            subtotal: totalTerpilih.toInt(),
                                            namaUser: widget.namaUser,
                                            noWaUser: widget.noWaUser,
                                          ),
                                        ),
                                      );
                                      // hapus dari keranjang hanya jika pesanan benar-benar dibuat
                                      if (AppState.daftarPesanan.length ==
                                          sebelum) {
                                        return;
                                      }
                                      widget.keranjang
                                          .removeWhere(dipilih.contains);
                                      if (!mounted) return;
                                      setState(() {
                                        _pilihItem
                                          ..clear()
                                          ..addAll(List.filled(
                                              widget.keranjang.length, true));
                                      });
                                    },
                          child: Text(
                            widget.isOffline
                                ? 'Offline - Tidak Bisa Checkout'
                                : AppState.isWarungBuka
                                    ? 'Checkout Pesanan'
                                    : 'Warung Tutup',
                            style: const TextStyle(fontWeight: FontWeight.bold),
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
}