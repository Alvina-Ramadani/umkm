import 'app_state.dart';

class Produk {
  final String nama;
  final int harga;
  final String kategori;
  final String subKategori;
  final String deskripsi;
  final String imagePath;
  final bool isBestSeller;
  final bool tersedia;
  final List<String>? pilihanMetode;
  final List<String>? pilihanVarian;

  Produk({
    required this.nama,
    required this.harga,
    required this.kategori,
    required this.subKategori,
    required this.deskripsi,
    required this.imagePath,
    this.isBestSeller = false,
    this.tersedia = true,
    this.pilihanMetode,
    this.pilihanVarian,
  });
}

class CartItem {
  final Produk produk;
  int jumlah;
  String? metode;
  String? varian;

  CartItem({
    required this.produk,
    required this.jumlah,
    this.metode,
    this.varian,
  });
}

const Map<String, String> _fotoBawaanMenu = {
  'MNU-01': 'assets/images/penyet_paha_bawah.jpeg',
  'MNU-02': 'assets/images/penyet_paha_atas.jpeg',
  'MNU-03': 'assets/images/penyet_dada.jpeg',
  'MNU-04': 'assets/images/bakar_paha_bawah.jpeg',
  'MNU-05': 'assets/images/bakar_paha_atas.jpeg',
  'MNU-06': 'assets/images/bakar_dada.jpeg',
  'TOP-01': 'assets/images/nasi.jpeg',
  'TOP-02': 'assets/images/kol.jpeg',
  'TOP-03': 'assets/images/sambal.jpeg',
  'TOP-04': 'assets/images/telur.jpeg',
  'TOP-05': 'assets/images/tempe.jpeg',
  'TOP-06': 'assets/images/tahu.jpeg',
  'TOP-07': 'assets/images/indomie_goreng.jpeg',
  'TOP-08': 'assets/images/indomie_rebus.jpeg',
  'TOP-09': 'assets/images/indomie_sambal_ijo.jpeg',
  'MNM-01': 'assets/images/sanqua.jpeg',
  'MNM-02': 'assets/images/le_minerale.jpeg',
};

// Menu andalan Warung Pojok untuk bagian Best Seller
const Set<String> _idBestSeller = {
  'MNU-01', // Ayam Penyet (Paha Bawah)
  'MNU-02', // Ayam Penyet (Paha Atas)
  'MNU-04', // Ayam Bakar (Paha Bawah)
  'MNU-05', // Ayam Bakar (Paha Atas)
  'TOP-09', // Indomie Goreng Sambal Ijo
};

bool _isKategoriMinuman(MenuStokItem item) {
  final idUpper = item.id.toUpperCase();
  final namaLower = item.nama.toLowerCase();
  final katLower = item.kategori.toLowerCase();
  if (idUpper.startsWith('MNM-') || katLower.contains('minuman')) {
    return true;
  }
  const kataMinuman = [
    'air mineral',
    'sanqua',
    'le mineral',
    'le minerale',
    'es teh',
    'es jeruk',
    'teh ',
    'kopi',
    'jus ',
    'minuman',
    'latte',
    'frappe',
    'sirup',
    'susu',
  ];
  return kataMinuman.any((k) => namaLower.contains(k));
}

// Mengambil seluruh menu & harga langsung dari data Pemilik (AppState.daftarStok)
List<Produk> get daftarProduk => AppState.daftarStok.map((m) {
      final bool isMinuman = _isKategoriMinuman(m);
      final List<String> listVarian = m.varian
          .map((v) => v.nama.trim())
          .where((nama) => nama.isNotEmpty)
          .toList();
      final String foto = (m.imagePath != null && m.imagePath!.isNotEmpty)
          ? m.imagePath!
          : (_fotoBawaanMenu[m.id] ?? '');

      return Produk(
        nama: m.nama,
        harga: m.harga,
        kategori: isMinuman ? 'Minuman' : 'Makanan',
        subKategori: isMinuman ? 'Minuman' : m.kategori,
        deskripsi: m.deskripsi.trim().isNotEmpty
            ? m.deskripsi
            : '${m.nama} khas Warung Pojok.',
        imagePath: foto,
        isBestSeller: _idBestSeller.contains(m.id),
        tersedia: m.tersedia,
        pilihanVarian: listVarian.isNotEmpty ? listVarian : null,
      );
    }).toList();

String formatRupiah(int angka) {
  String s = angka.toString();
  var result = '';
  int count = 0;
  for (int i = s.length - 1; i >= 0; i--) {
    count++;
    result = s[i] + result;
    if (count == 3 && i > 0) {
      result = '.' + result;
      count = 0;
    }
  }
  return "Rp $result";
}