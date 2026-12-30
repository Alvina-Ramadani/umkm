import '../models/app_state.dart';

class HasilProduk {
  final List<MenuStokItem> produk;
  final bool dariCache; // true = sedang offline / pakai data lokal

  const HasilProduk(this.produk, this.dariCache);
}

class ProdukRepository {
  static Future<HasilProduk> ambilProduk() async {
    try {
      // Nanti jika sudah punya URL REST API, panggil API di sini,
      // simpan ke AppState.daftarStok, lalu panggil AppState.simpanMenuKeLokal().
      // Untuk sekarang langsung dialihkan ke mode lokal/offline:
      throw Exception('Mode offline aktif');
    } catch (e) {
      // Ambil data tersimpan dari SharedPreferences lewat AppState
      await AppState.muatMenuDariLokal();
      return HasilProduk(AppState.daftarStok, true);
    }
  }
}