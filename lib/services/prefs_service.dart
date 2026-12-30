import 'package:shared_preferences/shared_preferences.dart';

class PrefsService {
  static const _kunciNama = 'nama_pengguna';
  static const _kunciWaktuAktif = 'waktu_terakhir_aktif';
  static const int batasTimeoutMenit = 1; // Ubah di sini jika ingin ganti durasi

  static Future<void> simpanNama(String nama) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kunciNama, nama);
    await simpanWaktuAktif();
  }

  static Future<void> simpanWaktuAktif() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
      _kunciWaktuAktif,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  /// Mengembalikan nama jika sesi masih berlaku (< 3 menit), null jika expired / belum login
  static Future<String?> ambilNamaJikaMasihAktif() async {
    final prefs = await SharedPreferences.getInstance();
    final nama = prefs.getString(_kunciNama);
    final waktuTerakhir = prefs.getInt(_kunciWaktuAktif);

    if (nama == null || waktuTerakhir == null) return null;

    final sekarang = DateTime.now().millisecondsSinceEpoch;
    final selisihMenit = (sekarang - waktuTerakhir) / (1000 * 60);

    if (selisihMenit > batasTimeoutMenit) {
      // Sudah lebih dari 3 menit -> hapus sesi agar wajib login ulang
      await hapusNama();
      return null;
    }

    return nama;
  }

  static Future<void> hapusNama() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kunciNama);
    await prefs.remove(_kunciWaktuAktif);
  }
}