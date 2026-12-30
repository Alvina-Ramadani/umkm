import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OwnerAccount {
  final String username;
  final String nama;
  final String noWa;
  String? pin;
  bool sudahAktivasi;

  OwnerAccount({
    required this.username,
    required this.nama,
    this.noWa = '0812-3456-7890',
    this.pin,
    this.sudahAktivasi = false,
  });

  Map<String, dynamic> toJson() => {
        'username': username,
        'nama': nama,
        'noWa': noWa,
        'pin': pin,
        'sudahAktivasi': sudahAktivasi,
      };

  factory OwnerAccount.fromJson(Map<String, dynamic> json) => OwnerAccount(
        username: json['username'],
        nama: json['nama'],
        noWa: json['noWa'] ?? '0812-3456-7890',
        pin: json['pin'],
        sudahAktivasi: json['sudahAktivasi'] ?? false,
      );
}

class StaffMember {
  final String id;
  final String username;
  String nama;
  String peran;
  String pin;
  bool aktif;

  StaffMember({
    required this.id,
    required this.username,
    required this.nama,
    required this.peran,
    required this.pin,
    this.aktif = true,
  });
}

class ResetPinRequest {
  final String usernameStaf;
  final String namaStaf;
  final String waktu;
  bool sudahDitangani;

  ResetPinRequest({
    required this.usernameStaf,
    required this.namaStaf,
    required this.waktu,
    this.sudahDitangani = false,
  });
}

class Varian {
  String nama;
  Uint8List? foto;
  Varian(this.nama, this.foto);
}

class MenuStokItem {
  int harga;
  List<Varian> varian;
  final String id;
  final String nama;
  final String deskripsi;
  final String kategori; // 'Menu Utama' atau 'Topping Tambahan'
  final String? imagePath;
  bool tersedia;

  MenuStokItem({
    required this.id,
    required this.nama,
    required this.deskripsi,
    required this.kategori,
    this.imagePath,
    this.tersedia = true,
    this.harga = 0,
    this.varian = const [],
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'deskripsi': deskripsi,
        'kategori': kategori,
        'imagePath': imagePath,
        'tersedia': tersedia,
        'harga': harga,
        'varian': varian.map((v) => v.nama).toList(),
      };

  factory MenuStokItem.fromJson(Map<String, dynamic> json) => MenuStokItem(
        id: json['id'],
        nama: json['nama'],
        deskripsi: json['deskripsi'],
        kategori: json['kategori'],
        imagePath: json['imagePath'],
        tersedia: json['tersedia'] ?? true,
        harga: json['harga'] ?? 0,
        varian: (json['varian'] as List<dynamic>? ?? [])
            .map((nama) => Varian(nama.toString(), null))
            .toList(),
      );
}

class VoucherItem {
  final String kode;
  final String judul;
  final String syarat;
  final int potongan;
  bool tersedia;

  VoucherItem({
    required this.kode,
    required this.judul,
    required this.syarat,
    this.potongan = 0,
    this.tersedia = true,
  });

  Map<String, dynamic> toJson() => {
        'kode': kode,
        'judul': judul,
        'syarat': syarat,
        'potongan': potongan,
        'tersedia': tersedia,
      };

  factory VoucherItem.fromJson(Map<String, dynamic> json) => VoucherItem(
        kode: json['kode'],
        judul: json['judul'],
        syarat: json['syarat'],
        potongan: json['potongan'] ?? 0,
        tersedia: json['tersedia'] ?? true,
      );
}

class PesananItem {
  final String namaProduk;
  final int jumlah;
  final int hargaSatuan;
  final String? catatan;
  final List<String>? rincianItem;
  int rating; // 0 = belum dinilai, 1-5 = jumlah bintang

  PesananItem({
    required this.namaProduk,
    required this.jumlah,
    required this.hargaSatuan,
    this.catatan,
    this.rincianItem,
    this.rating = 0,
  });

  Map<String, dynamic> toJson() => {
        'namaProduk': namaProduk,
        'jumlah': jumlah,
        'hargaSatuan': hargaSatuan,
        'catatan': catatan,
        'rincianItem': rincianItem,
        'rating': rating,
      };

  factory PesananItem.fromJson(Map<String, dynamic> json) => PesananItem(
        namaProduk: json['namaProduk'] ?? '',
        jumlah: json['jumlah'] ?? 1,
        hargaSatuan: json['hargaSatuan'] ?? 0,
        catatan: json['catatan'],
        rincianItem: json['rincianItem'] != null
            ? List<String>.from(json['rincianItem'])
            : null,
        rating: json['rating'] ?? 0,
      );
}

class Pesanan {
  final String id;
  final String namaPelanggan;
  final String noWa;
  final String waktu;
  final List<PesananItem> items;
  final int totalHarga;
  final String metodeBayar;
  final String kodeRefQris;
  final bool buktiQrisTersedia;
  final String? infoKurir;
  final String? platKurir;
  final String? catatanKurir;
  final String bankSumber;
  final String waktuBayar;
  String status;

  Pesanan({
    required this.id,
    required this.namaPelanggan,
    required this.noWa,
    required this.waktu,
    required this.items,
    required this.totalHarga,
    this.metodeBayar = 'QRIS',
    required this.kodeRefQris,
    this.buktiQrisTersedia = true,
    this.infoKurir,
    this.platKurir,
    this.catatanKurir,
    this.bankSumber = 'm-Banking / GoPay / DANA',
    this.waktuBayar = 'Hari ini, 16.03 WIB',
    required this.status,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'namaPelanggan': namaPelanggan,
        'noWa': noWa,
        'waktu': waktu,
        'item': items.map((i) => i.toJson()).toList(),
        'totalHarga': totalHarga,
        'metodeBayar': metodeBayar,
        'kodeRefQris': kodeRefQris,
        'buktiQrisTersedia': buktiQrisTersedia,
        'infoKurir': infoKurir,
        'platKurir': platKurir,
        'catatanKurir': catatanKurir,
        'bankSumber': bankSumber,
        'waktuBayar': waktuBayar,
        'status': status,
        'createdAt': FieldValue.serverTimestamp(),
      };

  factory Pesanan.fromJson(Map<String, dynamic> json) => Pesanan(
        id: json['id'] ?? '',
        namaPelanggan: json['namaPelanggan'] ?? '',
        noWa: json['noWa'] ?? '',
        waktu: json['waktu'] ?? '',
        items: ((json['item'] ?? json['items']) as List<dynamic>? ?? [])
            .map((e) => PesananItem.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        totalHarga: json['totalHarga'] ?? 0,
        metodeBayar: json['metodeBayar'] ?? 'QRIS',
        kodeRefQris: json['kodeRefQris'] ?? '',
        buktiQrisTersedia: json['buktiQrisTersedia'] ?? true,
        infoKurir: json['infoKurir'],
        platKurir: json['platKurir'],
        catatanKurir: json['catatanKurir'],
        bankSumber: json['bankSumber'] ?? 'm-Banking / GoPay / DANA',
        waktuBayar: json['waktuBayar'] ?? '',
        status: json['status'] ?? 'Diterima',
      );
}

class AppState {
  // Instance Firestore
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Status operasional warung
  static bool isWarungBuka = true;

  // ==================== FIRESTORE: STATUS WARUNG ====================
  static Future<void> simpanStatusWarung(bool isBuka) async {
    isWarungBuka = isBuka;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('warjok_is_warung_buka', isBuka);
      await _db.collection('pengaturan').doc('warung').set({
        'isWarungBuka': isBuka,
      }, SetOptions(merge: true));
    } catch (e) {}
  }

  static Future<void> muatStatusWarung() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.containsKey('warjok_is_warung_buka')) {
        isWarungBuka = prefs.getBool('warjok_is_warung_buka') ?? true;
      }
      final doc = await _db.collection('pengaturan').doc('warung').get();
      if (doc.exists && doc.data() != null) {
        isWarungBuka = doc.data()!['isWarungBuka'] ?? isWarungBuka;
        await prefs.setBool('warjok_is_warung_buka', isWarungBuka);
      }
    } catch (e) {}
  }

  // ==================== FIRESTORE: TENTANG KAMI ====================
  static Future<void> simpanTentangKami() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('warjok_judul_tentang_kami', judulTentangKami);
      await prefs.setString(
          'warjok_deskripsi_tentang_kami', deskripsiTentangKami);
      await prefs.setString('warjok_komitmen_kami', komitmenKami);
      await _db.collection('pengaturan').doc('tentang_kami').set({
        'judul': judulTentangKami,
        'deskripsi': deskripsiTentangKami,
        'komitmen': komitmenKami,
      }, SetOptions(merge: true));
    } catch (e) {}
  }

  static Future<void> muatTentangKami() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      judulTentangKami =
          prefs.getString('warjok_judul_tentang_kami') ?? judulTentangKami;
      deskripsiTentangKami =
          prefs.getString('warjok_deskripsi_tentang_kami') ??
              deskripsiTentangKami;
      komitmenKami =
          prefs.getString('warjok_komitmen_kami') ?? komitmenKami;

      final doc = await _db.collection('pengaturan').doc('tentang_kami').get();
      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        judulTentangKami = data['judul'] ?? judulTentangKami;
        deskripsiTentangKami = data['deskripsi'] ?? deskripsiTentangKami;
        komitmenKami = data['komitmen'] ?? komitmenKami;

        await prefs.setString('warjok_judul_tentang_kami', judulTentangKami);
        await prefs.setString(
            'warjok_deskripsi_tentang_kami', deskripsiTentangKami);
        await prefs.setString('warjok_komitmen_kami', komitmenKami);
      }
    } catch (e) {}
  }

  // Nomor WA pembeli yang sedang login agar pesanan terpisah per nomor
  static String noWaPembeliAktif = '';

  static String normalisasiNoWa(String noWa) =>
      noWa.replaceAll(RegExp(r'[^0-9]'), '');

  static List<Pesanan> get pesananPembeliAktif {
    final target = normalisasiNoWa(noWaPembeliAktif);
    if (target.isEmpty) return [];
    return daftarPesanan
        .where((p) => normalisasiNoWa(p.noWa) == target)
        .toList();
  }

  // ==================== FIRESTORE: MENU ====================
  static Future<void> simpanMenuKeFirestore() async {
    try {
      final batch = _db.batch();
      for (final item in daftarStok) {
        final ref = _db.collection('menu').doc(item.id);
        batch.set(ref, item.toJson());
      }
      await batch.commit();
    } catch (e) {
      // Abaikan jika offline agar tidak crash
    }
  }

  static Future<void> muatMenuDariFirestore() async {
    try {
      final snapshot = await _db.collection('menu').get();
      if (snapshot.docs.isEmpty) {
        // Jika koleksi masih kosong di Firebase, unggah data awal
        await simpanMenuKeFirestore();
        return;
      }
      daftarStok = snapshot.docs
          .map((doc) => MenuStokItem.fromJson(doc.data()))
          .toList();
    } catch (e) {
      // Tetap gunakan data lokal/default jika gagal
    }
  }

  // ==================== FIRESTORE: VOUCHER ====================
  static Future<void> simpanVoucherKeFirestore() async {
    try {
      final batch = _db.batch();
      for (final v in daftarVoucher) {
        final ref = _db.collection('voucher').doc(v.kode);
        batch.set(ref, v.toJson());
      }
      await batch.commit();
    } catch (e) {}
  }

  static Future<void> muatVoucherDariFirestore() async {
    try {
      final snapshot = await _db.collection('voucher').get();
      if (snapshot.docs.isEmpty) {
        await simpanVoucherKeFirestore();
        return;
      }
      daftarVoucher = snapshot.docs
          .map((doc) => VoucherItem.fromJson(doc.data()))
          .toList();
    } catch (e) {}
  }

  // ==================== FIRESTORE: PESANAN ====================
  static Future<void> simpanPesananKeFirestore(Pesanan pesanan) async {
    try {
      final docId = pesanan.id.replaceAll('#', '');
      await _db.collection('pesanan').doc(docId).set(pesanan.toJson());
    } catch (e) {}
  }

  static Future<void> muatPesananDariFirestore() async {
    try {
      final snapshot = await _db.collection('pesanan').get();
      if (snapshot.docs.isNotEmpty) {
        final listBaru = snapshot.docs
            .map((doc) => Pesanan.fromJson(doc.data()))
            .toList();
        listBaru.sort((a, b) => b.id.compareTo(a.id));
        daftarPesanan = listBaru;
      }
    } catch (e) {}
  }

  // ==================== FIRESTORE: AKUN PEMILIK ====================
  static Future<void> simpanAkunPemilikKeFirestore(OwnerAccount owner) async {
    try {
      await _db.collection('pemilik').doc(owner.username).set(owner.toJson());
    } catch (e) {}
  }

  static Future<void> muatAkunPemilikDariFirestore() async {
    try {
      final snapshot = await _db.collection('pemilik').get();
      if (snapshot.docs.isNotEmpty) {
        for (final doc in snapshot.docs) {
          final remote = OwnerAccount.fromJson(doc.data());
          final local = cariPemilik(remote.username);
          if (local != null) {
            local.pin = remote.pin;
            local.sudahAktivasi = remote.sudahAktivasi;
          }
        }
      }
    } catch (e) {}
  }

  // Notifikasi permintaan lupa PIN dari Asisten Dapur -> terkirim ke Ibu & Bapak Owner
  static List<ResetPinRequest> permintaanResetPinStaf = [];

  static List<ResetPinRequest> get permintaanResetPinAktif =>
      permintaanResetPinStaf.where((r) => !r.sudahDitangani).toList();

  static void kirimPermintaanResetPinStaf(StaffMember staf) {
    final now = DateTime.now();
    final jam = now.hour.toString().padLeft(2, '0');
    final menit = now.minute.toString().padLeft(2, '0');
    permintaanResetPinStaf.removeWhere(
      (r) =>
          !r.sudahDitangani &&
          r.usernameStaf.toLowerCase() == staf.username.toLowerCase(),
    );
    permintaanResetPinStaf.insert(
      0,
      ResetPinRequest(
        usernameStaf: staf.username,
        namaStaf: staf.nama,
        waktu: 'Hari ini, $jam.$menit WIB',
      ),
    );
  }

  static void selesaikanPermintaanResetPinStaf(String usernameStaf) {
    final target = usernameStaf.trim().toLowerCase();
    for (final req in permintaanResetPinStaf) {
      if (req.usernameStaf.toLowerCase() == target) {
        req.sudahDitangani = true;
      }
    }
  }

  // Jumlah akun pemilik yang sudah aktif
  static int get jumlahPemilikAktif =>
      daftarPemilik.where((o) => o.sudahAktivasi && o.pin != null).length;

  // Info Halaman Tentang Kami (bisa diubah dari halaman Admin)
  static String judulTentangKami = 'Tentang Warjok (Warung Pojok)';
  static String deskripsiTentangKami =
      'Warjok (Warung Pojok) merupakan usaha kuliner yang berdiri sejak tahun 2024 dan berlokasi di Jalan Maulana Yusuf. Usaha ini hadir untuk menyajikan hidangan ayam penyet dan ayam bakar dengan cita rasa gurih, sambal khas, serta harga yang ramah di kantong.\n\n'
      'Menu andalan kami meliputi paket Ayam Penyet dan Ayam Bakar (Paha Bawah, Paha Atas, serta Sayap/Dada) yang lengkap dengan nasi, dua sambal, dan kol goreng. Tersedia juga aneka tambahan seperti Indomie Goreng, Indomie Rebus, Indomie Goreng Sambal Ijo, Telor Ceplok/Dadar, Tempe, Tahu, serta minuman mineral dingin.';
  static String komitmenKami =
      'Kami ingin memberikan kemudahan kepada pelanggan dalam mengenal dan memesan berbagai pilihan menu Warjok. Melalui aplikasi ini, pelanggan dapat melihat katalog makanan dan minuman, mengetahui harga secara transparan, serta memesan menu favorit dengan lebih praktis.';

  // Kode Keamanan Pemilik sesuai Mockup
  static const String kodeAktivasiAwal = 'WP-AWAL1';
  static String masterCode = 'WP-2026';

  // Basis transaksi selesai hari ini sebelum pesanan simulasi di list
  static const int baseTransaksiSelesai = 19;
  static const int baseOmzetSelesai = 495500;

  // Simpan semua menu (lokal + Firestore)
  static Future<void> simpanMenuKeLokal() async {
    final prefs = await SharedPreferences.getInstance();
    final String jsonString =
        jsonEncode(daftarStok.map((item) => item.toJson()).toList());
    await prefs.setString('warjok_daftar_stok', jsonString);
    await simpanMenuKeFirestore();
  }

  // Muat kembali menu dari memori HP saat aplikasi dibuka
  static Future<void> muatMenuDariLokal() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString('warjok_daftar_stok');
    if (jsonString != null && jsonString.isNotEmpty) {
      final List<dynamic> decoded = jsonDecode(jsonString);
      daftarStok = decoded
          .map((e) => MenuStokItem.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
  }

  // Daftar ID menu yang di-Love / disukai pembeli (dipisahkan per nomor WA)
  static Set<String> favoritMenuIds = {};

  static String get _keyFavoritAktif {
    final noWa = normalisasiNoWa(noWaPembeliAktif);
    return noWa.isEmpty ? 'warjok_favorit_menu' : 'warjok_favorit_$noWa';
  }

  static bool isFavorit(String menuId) => favoritMenuIds.contains(menuId);

  static Future<void> toggleFavorit(String menuId) async {
    if (favoritMenuIds.contains(menuId)) {
      favoritMenuIds.remove(menuId);
    } else {
      favoritMenuIds.add(menuId);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyFavoritAktif, favoritMenuIds.toList());
  }

  static Future<void> muatFavoritDariLokal([String? noWa]) async {
    if (noWa != null && noWa.isNotEmpty) {
      noWaPembeliAktif = noWa;
    }
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_keyFavoritAktif);
    favoritMenuIds = list != null ? list.toSet() : {};
  }

  static void resetFavoritDiMemori() {
    favoritMenuIds.clear();
  }

  // Alamat Pengiriman Pembeli
  static String alamatPembeli = '';

  static Future<void> simpanAlamatKeLokal(String alamat) async {
    alamatPembeli = alamat;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('warjok_alamat_pembeli', alamat);
  }

  static Future<void> muatAlamatDariLokal() async {
    final prefs = await SharedPreferences.getInstance();
    alamatPembeli = prefs.getString('warjok_alamat_pembeli') ?? '';
  }

  // Daftar Voucher (dikendalikan Admin)
  static List<VoucherItem> daftarVoucher = [
    VoucherItem(
      kode: 'WARJOKHEMAT',
      judul: 'Diskon Rp 5.000',
      syarat: 'Minimal belanja Rp 25.000',
      potongan: 5000,
      tersedia: true,
    ),
    VoucherItem(
      kode: 'ONGKIRFREE',
      judul: 'Gratis Ongkir Lokal',
      syarat: 'Khusus area sekitar Jalan Maulana Yusuf',
      potongan: 0,
      tersedia: true,
    ),
  ];

  // Ambil hanya voucher yang sedang diaktifkan Admin
  static List<VoucherItem> get voucherTersedia =>
      daftarVoucher.where((v) => v.tersedia).toList();

  static Future<void> simpanVoucherKeLokal() async {
    final prefs = await SharedPreferences.getInstance();
    final String jsonString =
        jsonEncode(daftarVoucher.map((v) => v.toJson()).toList());
    await prefs.setString('warjok_daftar_voucher', jsonString);
    await simpanVoucherKeFirestore();
  }

  static Future<void> muatVoucherDariLokal() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString('warjok_daftar_voucher');
    if (jsonString != null && jsonString.isNotEmpty) {
      final List<dynamic> decoded = jsonDecode(jsonString);
      daftarVoucher = decoded
          .map((e) => VoucherItem.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
  }

  // Akun Pemilik
  static List<OwnerAccount> daftarPemilik = [
    OwnerAccount(
      username: 'ibu_owner',
      nama: 'Akun Pemilik (Ibu)',
      noWa: '0812-3456-7890',
      pin: null,
      sudahAktivasi: false,
    ),
    OwnerAccount(
      username: 'bapak_owner',
      nama: 'Akun Pemilik (Bapak)',
      noWa: '0813-9876-5432',
      pin: '1234',
      sudahAktivasi: true,
    ),
  ];

  // Daftar Tim / Asisten
  static List<StaffMember> daftarStaf = [
    StaffMember(
      id: 'STF-01',
      username: 'asisten_dapur',
      nama: 'Asisten Dapur',
      peran: 'Staf Dapur',
      pin: '1111',
      aktif: true,
    ),
  ];

  // Daftar Stok Menu Utama & Topping Tambahan
  static List<MenuStokItem> daftarStok = [
    MenuStokItem(
      id: 'MNU-01',
      nama: 'Ayam Penyet (Paha Bawah)',
      deskripsi: 'Paha bawah + Nasi + Dua Sambal + Kol Goreng',
      kategori: 'Menu Utama',
      harga: 13000,
      tersedia: true,
      varian: [
        Varian('Sambal Dipisah', null),
        Varian('Sedang', null),
        Varian('Pedas', null),
      ],
    ),
    MenuStokItem(
      id: 'MNU-02',
      nama: 'Ayam Penyet (Paha Atas)',
      deskripsi: 'Paha atas + Nasi + Dua Sambal + Kol Goreng',
      kategori: 'Menu Utama',
      harga: 15000,
      tersedia: true,
      varian: [
        Varian('Sambal Dipisah', null),
        Varian('Sedang', null),
        Varian('Pedas', null),
      ],
    ),
    MenuStokItem(
      id: 'MNU-03',
      nama: 'Ayam Penyet (Sayap / Dada)',
      deskripsi: 'Sayap / Dada + Nasi + Dua Sambal + Kol Goreng',
      kategori: 'Menu Utama',
      harga: 16000,
      tersedia: true,
      varian: [
        Varian('Sambal Dipisah', null),
        Varian('Sedang', null),
        Varian('Pedas', null),
      ],
    ),
    MenuStokItem(
      id: 'MNU-04',
      nama: 'Ayam Bakar (Paha Bawah)',
      deskripsi: 'Paha bawah + Nasi + Dua Sambal + Kol Goreng',
      kategori: 'Menu Utama',
      harga: 13000,
      tersedia: true,
      varian: [
        Varian('Manis', null),
        Varian('Sedang', null),
        Varian('Pedas', null),
      ],
    ),
    MenuStokItem(
      id: 'MNU-05',
      nama: 'Ayam Bakar (Paha Atas)',
      deskripsi: 'Paha atas + Nasi + Dua Sambal + Kol Goreng',
      kategori: 'Menu Utama',
      harga: 15000,
      tersedia: true,
      varian: [
        Varian('Manis', null),
        Varian('Sedang', null),
        Varian('Pedas', null),
      ],
    ),
    MenuStokItem(
      id: 'MNU-06',
      nama: 'Ayam Bakar (Sayap / Dada)',
      deskripsi: 'Sayap / Dada + Nasi + Dua Sambal + Kol Goreng',
      kategori: 'Menu Utama',
      harga: 16000,
      tersedia: true,
      varian: [
        Varian('Manis', null),
        Varian('Sedang', null),
        Varian('Pedas', null),
      ],
    ),
    MenuStokItem(
      id: 'TOP-01',
      nama: 'Nasi',
      deskripsi: 'Tambahan nasi putih hangat',
      kategori: 'Topping Tambahan',
      harga: 5000,
      tersedia: true,
    ),
    MenuStokItem(
      id: 'TOP-02',
      nama: 'Extra Kol Goreng',
      deskripsi: 'Sayur kol goreng gurih',
      kategori: 'Topping Tambahan',
      harga: 3000,
      tersedia: true,
    ),
    MenuStokItem(
      id: 'TOP-03',
      nama: 'Extra Sambal Ijo / Merah',
      deskripsi: 'Tambahan sambal khas Warjok',
      kategori: 'Topping Tambahan',
      harga: 3000,
      tersedia: true,
      varian: [
        Varian('Sambal Ijo', null),
        Varian('Sambal Merah', null),
      ],
    ),
    MenuStokItem(
      id: 'TOP-04',
      nama: 'Telor Ceplok / Dadar',
      deskripsi: 'Telur goreng sesuai pilihan',
      kategori: 'Topping Tambahan',
      harga: 5000,
      tersedia: true,
      varian: [
        Varian('Ceplok', null),
        Varian('Dadar', null),
      ],
    ),
    MenuStokItem(
      id: 'TOP-05',
      nama: 'Tempe',
      deskripsi: 'Tempe goreng hangat',
      kategori: 'Topping Tambahan',
      harga: 1000,
      tersedia: true,
    ),
    MenuStokItem(
      id: 'TOP-06',
      nama: 'Tahu',
      deskripsi: 'Tahu goreng',
      kategori: 'Topping Tambahan',
      harga: 2000,
      tersedia: true,
    ),
    MenuStokItem(
      id: 'TOP-07',
      nama: 'Indomie Goreng',
      deskripsi: 'Indomie goreng klasik',
      kategori: 'Topping Tambahan',
      harga: 7000,
      tersedia: true,
      varian: [
        Varian('Tidak Pedas', null),
        Varian('Pedas', null),
        Varian('Ekstra Pedas', null),
      ],
    ),
    MenuStokItem(
      id: 'TOP-08',
      nama: 'Indomie Rebus',
      deskripsi: 'Indomie kuah hangat',
      kategori: 'Topping Tambahan',
      harga: 7000,
      tersedia: true,
      varian: [
        Varian('Tidak Pedas', null),
        Varian('Pedas', null),
        Varian('Ekstra Pedas', null),
      ],
    ),
    MenuStokItem(
      id: 'TOP-09',
      nama: 'Indomie Goreng Sambal Ijo',
      deskripsi: 'Indomie goreng pedas sambal ijo',
      kategori: 'Topping Tambahan',
      harga: 9000,
      tersedia: true,
      varian: [
        Varian('Sedang', null),
        Varian('Pedas', null),
      ],
    ),
    MenuStokItem(
      id: 'MNM-01',
      nama: 'Air Mineral Sanqua',
      deskripsi: 'Air mineral kemasan',
      kategori: 'Topping Tambahan',
      harga: 2000,
      tersedia: true,
      varian: [
        Varian('Dingin', null),
        Varian('Biasa / Normal', null),
      ],
    ),
    MenuStokItem(
      id: 'MNM-02',
      nama: 'Le Mineral',
      deskripsi: 'Air mineral kemasan',
      kategori: 'Topping Tambahan',
      harga: 3000,
      tersedia: true,
      varian: [
        Varian('Dingin', null),
        Varian('Biasa / Normal', null),
      ],
    ),
  ];

  // Daftar Pesanan Masuk
  static List<Pesanan> daftarPesanan = [
    Pesanan(
      id: '#WP-015',
      namaPelanggan: 'Wita',
      noWa: '0812-3456-7890',
      waktu: '16.02 WIB',
      items: [
        PesananItem(
          namaProduk: 'Ayam Bakar (Paha Bawah)',
          jumlah: 2,
          hargaSatuan: 13000,
          rincianItem: [
            'Item 1: + Extra Kol Goreng, Tahu',
            'Item 2: + Extra Sambal Ijo',
          ],
        ),
      ],
      totalHarga: 34000,
      kodeRefQris: 'QRIS-WP-015',
      infoKurir: 'Diambil Ojol: Gojek - Budi',
      platKurir: 'B 1234 XYZ',
      catatanKurir: 'Kurir Pesanan Mandiri oleh Pembeli',
      bankSumber: 'm-Banking / GoPay / DANA',
      waktuBayar: 'Hari ini, 16.03 WIB',
      status: 'Menunggu Verifikasi QRIS',
    ),
    Pesanan(
      id: '#WP-014',
      namaPelanggan: 'Pak Joko',
      noWa: '0813-2233-4455',
      waktu: '15.40 WIB',
      items: [
        PesananItem(
          namaProduk: 'Ayam Penyet (Paha Atas)',
          jumlah: 1,
          hargaSatuan: 15000,
        ),
      ],
      totalHarga: 15000,
      kodeRefQris: 'QRIS-WP-014',
      waktuBayar: 'Hari ini, 15.41 WIB',
      status: 'Selesai',
    ),
    Pesanan(
      id: '#WP-013',
      namaPelanggan: 'Nadia Putri',
      noWa: '0857-9876-5432',
      waktu: '15.20 WIB',
      items: [
        PesananItem(
          namaProduk: 'Ayam Penyet (Sayap / Dada)',
          jumlah: 1,
          hargaSatuan: 16000,
          catatan: 'Sambal dipisah',
        ),
        PesananItem(
          namaProduk: 'Indomie Goreng Sambal Ijo',
          jumlah: 1,
          hargaSatuan: 9000,
        ),
      ],
      totalHarga: 25000,
      kodeRefQris: 'QRIS-WP-013',
      waktuBayar: 'Hari ini, 15.22 WIB',
      status: 'Diproses Dapur',
    ),
  ];

  static OwnerAccount? cariPemilik(String username) {
    final target = username.trim().toLowerCase();
    for (final owner in daftarPemilik) {
      if (owner.username.toLowerCase() == target) return owner;
    }
    return null;
  }

  static StaffMember? cariStaf(String username) {
    final target = username.trim().toLowerCase();
    for (final staf in daftarStaf) {
      if (staf.username.toLowerCase() == target) return staf;
    }
    return null;
  }

  static bool isUsernameSudahDipakai(String username) {
    final target = username.trim().toLowerCase();
    if (daftarPemilik.any((o) => o.username.toLowerCase() == target)) return true;
    if (daftarStaf.any((s) => s.username.toLowerCase() == target)) return true;
    return false;
  }

  static void tambahPesananBaru({
    required String namaPelanggan,
    required String noWa,
    required List<PesananItem> items,
    required int totalHarga,
    String metodeBayar = 'QRIS',
  }) {
    final now = DateTime.now();
    final kodeUnik =
        (now.millisecondsSinceEpoch % 10000).toString().padLeft(4, '0');
    final jam = now.hour.toString().padLeft(2, '0');
    final menit = now.minute.toString().padLeft(2, '0');
    final noWaFinal = (noWa.trim().isEmpty || noWa.trim() == '-')
        ? noWaPembeliAktif
        : noWa.trim();

    final pesananBaru = Pesanan(
      id: '#WP-$kodeUnik',
      namaPelanggan: namaPelanggan,
      noWa: noWaFinal,
      waktu: '$jam.$menit WIB',
      items: items,
      totalHarga: totalHarga,
      kodeRefQris: 'QRIS-WP-$kodeUnik',
      waktuBayar: 'Hari ini, $jam.$menit WIB',
      metodeBayar: metodeBayar,
      status: metodeBayar.startsWith('COD')
          ? 'Diterima'
          : 'Menunggu Verifikasi QRIS',
    );

    daftarPesanan.insert(0, pesananBaru);
    // Simpan langsung ke Cloud Firestore
    simpanPesananKeFirestore(pesananBaru);
  }
}