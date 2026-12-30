import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/app_state.dart';
import '../services/prefs_service.dart';
import 'home_screen.dart';
import 'owner_dashboard_screen.dart';

enum _HalamanAuth { loginUtama, aktivasiPemilik, resetPinPemilik }

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Warna Tema Hijau
  static const Color _greenPrimary = Color(0xFF2E7D32);
  static const Color _greenDark = Color(0xFF1B5E20);
  static const Color _greenSoftBg = Color(0xFFF1F8E9);
  static const Color _greenTint = Color(0xFFE8F5E9);
  static const Color _greenBorder = Color(0xFFC8E6C9);

  // Navigasi 3 Halaman Mockup dalam Login Satu Pintu
  _HalamanAuth _halaman = _HalamanAuth.loginUtama;

  // Toggle pada Login Utama: false = Pembeli, true = Tim Warung / Admin
  bool _isTimWarung = true;

  // --- Controller Pembeli ---
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _waController = TextEditingController();
  String? _nameError;
  String? _waError;

  // --- Controller Login Utama (Tim Warung / Admin) ---
  final TextEditingController _usernameTimController = TextEditingController(text: 'ibu_owner');
  final TextEditingController _pinMasukController = TextEditingController();
  bool _obscurePinMasuk = true;
  String? _loginTimError;

  // --- Controller Aktivasi Akun Pemilik (Mockup 1) ---
  final TextEditingController _aktUsernameController = TextEditingController(text: 'ibu_owner');
  final TextEditingController _aktKodeController = TextEditingController(text: 'WP-AWAL1');
  final TextEditingController _aktPinBaruController = TextEditingController();
  final TextEditingController _aktKonfirmasiPinController = TextEditingController();
  bool _obscureAktPin = true;
  String? _aktivasiError;

  // --- Controller Atur Ulang PIN Pemilik (Mockup 3) ---
  final TextEditingController _resetUsernameController = TextEditingController(text: 'ibu_owner');
  final TextEditingController _resetMasterCodeController = TextEditingController();
  final TextEditingController _resetPinBaruController = TextEditingController();
  bool _obscureResetPin = true;
  String? _resetError;

  @override
  void initState() {
    super.initState();
    AppState.muatAkunPemilikDariFirestore().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _waController.dispose();
    _usernameTimController.dispose();
    _pinMasukController.dispose();
    _aktUsernameController.dispose();
    _aktKodeController.dispose();
    _aktPinBaruController.dispose();
    _aktKonfirmasiPinController.dispose();
    _resetUsernameController.dispose();
    _resetMasterCodeController.dispose();
    _resetPinBaruController.dispose();
    super.dispose();
  }

  void _validateName(String value) {
    setState(() {
      if (value.isEmpty) {
        _nameError = 'Nama wajib diisi';
      } else if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value)) {
        _nameError = 'Nama hanya boleh berisi huruf dan spasi';
      } else if (value.length < 3) {
        _nameError = 'Nama minimal harus 3 huruf';
      } else {
        _nameError = null;
      }
    });
  }

  void _validateWa(String value) {
    setState(() {
      if (value.isEmpty) {
        _waError = 'Nomor WhatsApp wajib diisi';
      } else if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
        _waError = 'Nomor WhatsApp hanya boleh berisi angka';
      } else if (value.length < 10 || value.length > 13) {
        _waError = 'Nomor WhatsApp harus terdiri dari 10-13 digit';
      } else {
        _waError = null;
      }
    });
  }

  // Kirim notifikasi lupa PIN asisten langsung ke akun Ibu Owner & Bapak Owner
  void _kirimNotifLupaPinKeOwner(StaffMember staf) {
    AppState.kirimPermintaanResetPinStaf(staf);
    setState(() {
      _loginTimError = null;
      _halaman = _HalamanAuth.loginUtama;
    });

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.notifications_active_outlined, color: _greenPrimary),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Notifikasi Lupa PIN Terkirim',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Text(
          'Permintaan lupa PIN untuk akun ${staf.nama} (@${staf.username}) telah langsung dikirim ke akun Ibu Owner dan Bapak Owner.\n\n'
          'Silakan tunggu Pemilik mereset PIN Anda melalui Dashboard Pemilik.',
          style: const TextStyle(fontSize: 13.5, height: 1.45),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _greenPrimary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }

  // Proses Login Tim Warung / Admin (Mockup 2)
  void _prosesLoginTim() {
    final username = _usernameTimController.text.trim().toLowerCase();
    final pin = _pinMasukController.text.trim();

    if (username.isEmpty) {
      setState(() => _loginTimError = 'Username / ID Tim wajib diisi.');
      return;
    }

    // 1. Cek apakah akun Pemilik
    final owner = AppState.cariPemilik(username);
    if (owner != null) {
      // Jika belum aktivasi pertama kali -> arahkan ke halaman Aktivasi Akun Pemilik (Mockup 1)
      if (!owner.sudahAktivasi || owner.pin == null) {
        setState(() {
          _aktUsernameController.text = owner.username;
          _aktKodeController.text = AppState.kodeAktivasiAwal;
          _aktPinBaruController.clear();
          _aktKonfirmasiPinController.clear();
          _aktivasiError = null;
          _loginTimError = null;
          _halaman = _HalamanAuth.aktivasiPemilik;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Akun ${owner.username} belum diaktivasi. Silakan buat PIN pribadi terlebih dahulu.'),
            backgroundColor: _greenPrimary,
          ),
        );
        return;
      }

      if (pin.length != 4) {
        setState(() => _loginTimError = 'Masukkan PIN Masuk 4 angka.');
        return;
      }

      if (owner.pin == pin) {
        setState(() => _loginTimError = null);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => OwnerDashboardScreen(
              usernameAktif: owner.username,
              namaPengguna: owner.nama,
              isPemilik: true,
            ),
          ),
        );
        return;
      } else {
        setState(() => _loginTimError = 'PIN salah untuk akun ${owner.username}.');
        return;
      }
    }

    // 2. Cek apakah akun Staf / Asisten
    final staf = AppState.cariStaf(username);
    if (staf != null) {
      if (!staf.aktif) {
        setState(() => _loginTimError = 'Akun staf sedang dinonaktifkan.');
        return;
      }
      if (pin.length != 4) {
        setState(() => _loginTimError = 'Masukkan PIN Masuk 4 angka.');
        return;
      }
      if (staf.pin == pin) {
        setState(() => _loginTimError = null);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => OwnerDashboardScreen(
              usernameAktif: staf.username,
              namaPengguna: '${staf.nama} (${staf.peran})',
              isPemilik: false,
            ),
          ),
        );
        return;
      } else {
        setState(() => _loginTimError = 'PIN salah untuk akun ${staf.username}.');
        return;
      }
    }

    setState(() => _loginTimError = 'Username "$username" tidak ditemukan.');
  }

  // Proses Aktivasi Akun Pemilik (Mockup 1)
  void _prosesAktivasiPemilik() {
    final username = _aktUsernameController.text.trim().toLowerCase();
    final kodeAwal = _aktKodeController.text.trim().toUpperCase();
    final pinBaru = _aktPinBaruController.text.trim();
    final konfirmasiPin = _aktKonfirmasiPinController.text.trim();

    if (username.isEmpty) {
      setState(() => _aktivasiError = 'Username pemilik wajib diisi.');
      return;
    }

    final owner = AppState.cariPemilik(username);
    if (owner == null) {
      setState(() => _aktivasiError = 'Username pemilik tidak ditemukan.');
      return;
    }
    if (kodeAwal != AppState.kodeAktivasiAwal) {
      setState(() => _aktivasiError = 'Kode Aktivasi Awal tidak valid. Gunakan ${AppState.kodeAktivasiAwal}.');
      return;
    }
    if (pinBaru.length != 4 || konfirmasiPin.length != 4) {
      setState(() => _aktivasiError = 'PIN Baru wajib terdiri dari 4 angka.');
      return;
    }
    if (pinBaru != konfirmasiPin) {
      setState(() => _aktivasiError = 'Ulangi PIN Baru (Konfirmasi) tidak cocok.');
      return;
    }

    setState(() {
      owner.pin = pinBaru;
      owner.sudahAktivasi = true;
      _aktivasiError = null;
    });
    AppState.simpanAkunPemilikKeFirestore(owner);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Aktivasi ${owner.username} berhasil! Selamat datang di Dashboard.'),
        backgroundColor: _greenPrimary,
      ),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => OwnerDashboardScreen(
          usernameAktif: owner.username,
          namaPengguna: owner.nama,
          isPemilik: true,
        ),
      ),
    );
  }

  // Proses Atur Ulang PIN Pemilik (Mockup 3)
  void _prosesResetPinPemilik() {
    final username = _resetUsernameController.text.trim().toLowerCase();
    final masterCode = _resetMasterCodeController.text.trim().toUpperCase();
    final pinBaru = _resetPinBaruController.text.trim();

    // Jika yang dimasukkan ternyata akun Asisten Dapur -> kirim notif ke Pemilik
    final staf = AppState.cariStaf(username);
    if (staf != null) {
      _kirimNotifLupaPinKeOwner(staf);
      return;
    }

    final owner = AppState.cariPemilik(username);
    if (owner == null) {
      setState(() => _resetError = 'Username pemilik tidak ditemukan (contoh: ibu_owner).');
      return;
    }
    if (masterCode != AppState.masterCode) {
      setState(() => _resetError = 'Kode Pemulihan Warung (Master Code) salah.');
      return;
    }
    if (pinBaru.length != 4) {
      setState(() => _resetError = 'PIN Baru wajib terdiri dari 4 angka.');
      return;
    }

    setState(() {
      owner.pin = pinBaru;
      owner.sudahAktivasi = true;
      _resetError = null;
    });
    AppState.simpanAkunPemilikKeFirestore(owner);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('PIN ${owner.username} berhasil diatur ulang! Masuk ke Dashboard...'),
        backgroundColor: _greenPrimary,
      ),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => OwnerDashboardScreen(
          usernameAktif: owner.username,
          namaPengguna: owner.nama,
          isPemilik: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _greenSoftBg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  constraints: const BoxConstraints(maxWidth: 420),
                  padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: _greenPrimary.withOpacity(0.10),
                        blurRadius: 22,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: _buildKontenHalaman(),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Warung Pojok Tangerang © 2026 • Demo UAS Web App',
                  style: TextStyle(fontSize: 11.5, color: Colors.black54),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKontenHalaman() {
    switch (_halaman) {
      case _HalamanAuth.loginUtama:
        return _buildHalamanLoginUtama();
      case _HalamanAuth.aktivasiPemilik:
        return _buildHalamanAktivasiPemilik();
      case _HalamanAuth.resetPinPemilik:
        return _buildHalamanResetPinPemilik();
    }
  }

  // ==================== LOGO TUNGGAL WARJOK ====================
  Widget _buildSingleLogoIcon() {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: _greenTint,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _greenBorder, width: 1.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.asset(
          'assets/images/warjok_icon.jpg',
          width: 72,
          height: 72,
          fit: BoxFit.cover,
          errorBuilder: (c, o, s) => const Icon(
            Icons.fastfood_rounded,
            size: 36,
            color: _greenPrimary,
          ),
        ),
      ),
    );
  }

  // ==================== HELPER FIELD STYLE SESUAI MOCKUP ====================
  Widget _buildFieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1F2937),
          ),
        ),
      ),
    );
  }

  Widget _buildHelperText(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: const TextStyle(fontSize: 11.5, color: Colors.black54),
        ),
      ),
    );
  }

  InputDecoration _mockupInputDecoration({
    required IconData prefixIcon,
    String? hintText,
    Widget? suffixIcon,
    bool readOnly = false,
    String? errorText,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: Colors.black38, fontSize: 14),
      errorText: errorText,
      counterText: '',
      filled: true,
      fillColor: readOnly ? const Color(0xFFF3F4F6) : Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      prefixIcon: Icon(prefixIcon, size: 20, color: Colors.black54),
      suffixIcon: suffixIcon,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _greenPrimary, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red, width: 1.6),
      ),
    );
  }

  // ==================== MOCKUP 2: HALAMAN LOGIN UTAMA ====================
  Widget _buildHalamanLoginUtama() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildSingleLogoIcon(),
        const SizedBox(height: 12),
        const Text(
          'Warung Pojok',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: _greenPrimary,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Satu Pintu Masuk (Pembeli & Tim Warung)',
          style: TextStyle(fontSize: 13, color: Colors.black54),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),

        // Pill Badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _greenTint,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.bolt, size: 15, color: _greenPrimary),
              SizedBox(width: 4),
              Text(
                'Aplikasi Web Demo UAS • Multi-User',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: _greenDark,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Segmented Toggle: Pembeli vs Tim Warung / Admin (dengan badge centang di kanan atas)
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFD1D5DB)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _isTimWarung = false;
                        _loginTimError = null;
                      }),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: !_isTimWarung ? _greenPrimary : Colors.transparent,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.shopping_bag_outlined,
                              size: 16,
                              color: !_isTimWarung ? Colors.white : Colors.black87,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Pembeli',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: !_isTimWarung ? Colors.white : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _isTimWarung = true;
                        _loginTimError = null;
                      }),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: _isTimWarung ? _greenPrimary : Colors.transparent,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.key_outlined,
                              size: 16,
                              color: _isTimWarung ? Colors.white : Colors.black87,
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                'Tim Warung / Admin',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: _isTimWarung ? Colors.white : Colors.black87,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_isTimWarung)
              Positioned(
                top: -6,
                right: -6,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: _greenPrimary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(Icons.check, size: 12, color: Colors.white),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),

        if (!_isTimWarung) _buildFormPembeli() else _buildFormTimWarung(),
      ],
    );
  }

  Widget _buildFormPembeli() {
    final bool isFormValid = _nameController.text.isNotEmpty &&
        _waController.text.isNotEmpty &&
        _nameError == null &&
        _waError == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildFieldLabel('Nama Lengkap'),
        TextField(
          controller: _nameController,
          onChanged: _validateName,
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]'))],
          decoration: _mockupInputDecoration(
            prefixIcon: Icons.person_outline,
            hintText: 'Masukkan nama Anda',
            errorText: _nameError,
          ),
        ),
        const SizedBox(height: 14),
        _buildFieldLabel('Nomor WhatsApp'),
        TextField(
          controller: _waController,
          onChanged: _validateWa,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: _mockupInputDecoration(
            prefixIcon: Icons.phone_outlined,
            hintText: 'Contoh: 081234567890',
            errorText: _waError,
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 48,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isFormValid ? _greenPrimary : const Color(0xFFA5D6A7),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: isFormValid
                ? () async {
                    final nama = _nameController.text.trim();
                    final noWa = _waController.text.trim();
                    AppState.noWaPembeliAktif = noWa;

                    // Simpan nama & waktu login ke SharedPreferences (session 3 menit)
                    await PrefsService.simpanNama(nama);
                    if (!mounted) return;

                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => HomeScreen(
                          namaUser: nama,
                          noWaUser: noWa,
                        ),
                      ),
                    );
                  }
                : null,
            child: const Text(
              'Masuk sebagai Pembeli',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFormTimWarung() {
    final String inputUsername = _usernameTimController.text.trim().toLowerCase();
    final StaffMember? stafTerdeteksi = AppState.cariStaf(inputUsername);

    // Hilangkan banner aktivasi akun pemilik jika sudah ada >= 2 akun pemilik aktif
    // atau ketika username yang diketik adalah akun Asisten Dapur / Staf
    final bool tampilkanBannerAktivasi =
        AppState.jumlahPemilikAktif < 2 &&
        AppState.daftarPemilik.any((o) => !o.sudahAktivasi || o.pin == null) &&
        stafTerdeteksi == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (tampilkanBannerAktivasi) ...[
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () {
              final pemilikBelumAktif = AppState.daftarPemilik.firstWhere(
                (o) => !o.sudahAktivasi || o.pin == null,
                orElse: () => AppState.daftarPemilik.first,
              );
              setState(() {
                _loginTimError = null;
                _aktUsernameController.text = pemilikBelumAktif.username;
                _aktKodeController.text = AppState.kodeAktivasiAwal;
                _aktPinBaruController.clear();
                _aktKonfirmasiPinController.clear();
                _aktivasiError = null;
                _halaman = _HalamanAuth.aktivasiPemilik;
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              decoration: BoxDecoration(
                color: _greenTint,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _greenBorder),
              ),
              child: const Row(
                children: [
                  Icon(Icons.workspace_premium_outlined, size: 20, color: _greenPrimary),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Masuk sebagai Pemilik (Ibu / Bapak) • Aktivasi',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right, size: 18, color: _greenPrimary),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Field Username / ID Tim
        _buildFieldLabel('Username / ID Tim'),
        TextField(
          controller: _usernameTimController,
          onChanged: (_) => setState(() => _loginTimError = null),
          decoration: _mockupInputDecoration(
            prefixIcon: Icons.person_outline,
            hintText: 'ibu_owner',
          ),
        ),
        _buildHelperText('Contoh: ibu_owner, bapak_owner, asisten_dapur'),
        const SizedBox(height: 14),

        // Field PIN Masuk (4 Angka)
        _buildFieldLabel('PIN Masuk (4 Angka)'),
        TextField(
          controller: _pinMasukController,
          keyboardType: TextInputType.number,
          obscureText: _obscurePinMasuk,
          maxLength: 4,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: _mockupInputDecoration(
            prefixIcon: Icons.key_outlined,
            hintText: '••••',
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePinMasuk ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                size: 20,
                color: Colors.black54,
              ),
              onPressed: () => setState(() => _obscurePinMasuk = !_obscurePinMasuk),
            ),
          ),
          onSubmitted: (_) => _prosesLoginTim(),
        ),
        const SizedBox(height: 10),

        // Link Lupa PIN
        Align(
          alignment: Alignment.centerLeft,
          child: InkWell(
            onTap: () {
              final staf = AppState.cariStaf(
                _usernameTimController.text.trim().toLowerCase(),
              );
              if (staf != null) {
                _kirimNotifLupaPinKeOwner(staf);
                return;
              }
              setState(() {
                _resetUsernameController.text =
                    _usernameTimController.text.trim().isNotEmpty
                        ? _usernameTimController.text.trim()
                        : 'ibu_owner';
                _resetMasterCodeController.clear();
                _resetPinBaruController.clear();
                _resetError = null;
                _halaman = _HalamanAuth.resetPinPemilik;
              });
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    stafTerdeteksi != null
                        ? Icons.notifications_active_outlined
                        : Icons.lock_reset,
                    size: 17,
                    color: _greenPrimary,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      stafTerdeteksi != null
                          ? 'Lupa PIN? Kirim Notifikasi ke Pemilik (Ibu / Bapak)'
                          : 'Lupa PIN? Atur Ulang Sendiri',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _greenPrimary,
                        decoration: TextDecoration.underline,
                        decorationColor: _greenPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        if (_loginTimError != null) ...[
          const SizedBox(height: 8),
          Text(
            _loginTimError!,
            style: const TextStyle(color: Colors.red, fontSize: 12),
          ),
        ],
        const SizedBox(height: 16),

        // Tombol Utama: Masuk ke Dashboard
        SizedBox(
          height: 48,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _greenPrimary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: _prosesLoginTim,
            child: const Text(
              'Masuk ke Dashboard',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  // ==================== MOCKUP 1: AKTIVASI AKUN PEMILIK ====================
  Widget _buildHalamanAktivasiPemilik() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: InkWell(
            onTap: () => setState(() {
              _aktivasiError = null;
              _halaman = _HalamanAuth.loginUtama;
            }),
            child: const Padding(
              padding: EdgeInsets.only(bottom: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.arrow_back, size: 16, color: _greenPrimary),
                  SizedBox(width: 4),
                  Text(
                    'Kembali ke Login',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: _greenPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Center(child: _buildSingleLogoIcon()),
        const SizedBox(height: 10),
        const Text(
          'Aktivasi Akun Pemilik',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w800,
            color: _greenPrimary,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Login Pertama Kali • Buat PIN Pribadi Anda',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12.5, color: Colors.black54),
        ),
        const SizedBox(height: 12),

        // Pill Badge
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _greenTint,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.bolt, size: 15, color: _greenPrimary),
                SizedBox(width: 4),
                Text(
                  'Akun Pemilik Warung Pojok • Demo UAS',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: _greenDark,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Info Box
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _greenTint,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _greenBorder),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.key_outlined, size: 18, color: _greenPrimary),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Selamat datang! Ini adalah login pertama kali. Silakan masukkan username pemilik, kode aktivasi dari developer, dan buat PIN baru 4 angka untuk keamanan warung Anda.',
                  style: TextStyle(fontSize: 12, height: 1.35, color: Color(0xFF1F2937)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Field 1: Username
        _buildFieldLabel('Username'),
        TextField(
          controller: _aktUsernameController,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9_]')),
          ],
          decoration: _mockupInputDecoration(
            prefixIcon: Icons.person_outline,
            hintText: 'Contoh: ibu_owner atau bapak_owner',
          ),
        ),
        _buildHelperText('Masukkan username pemilik (contoh: ibu_owner / bapak_owner)'),
        const SizedBox(height: 14),

        // Field 2: Kode Aktivasi Awal (dari Developer)
        _buildFieldLabel('Kode Aktivasi Awal (dari Developer)'),
        TextField(
          controller: _aktKodeController,
          textCapitalization: TextCapitalization.characters,
          decoration: _mockupInputDecoration(
            prefixIcon: Icons.key_outlined,
            hintText: 'WP-AWAL1',
          ),
        ),
        _buildHelperText('Masukkan kode awal yang diberikan tim pengembang'),
        const SizedBox(height: 14),

        // Field 3: Buat PIN Baru (4 Angka)
        _buildFieldLabel('Buat PIN Baru (4 Angka)'),
        TextField(
          controller: _aktPinBaruController,
          keyboardType: TextInputType.number,
          obscureText: _obscureAktPin,
          maxLength: 4,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: _mockupInputDecoration(
            prefixIcon: Icons.lock_outline,
            hintText: '••••',
            suffixIcon: IconButton(
              icon: Icon(
                _obscureAktPin ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                size: 20,
                color: Colors.black54,
              ),
              onPressed: () => setState(() => _obscureAktPin = !_obscureAktPin),
            ),
          ),
        ),
        _buildHelperText('Buat 4 angka rahasia yang mudah Ibu / Bapak ingat'),
        const SizedBox(height: 14),

        // Field 4: Ulangi PIN Baru (Konfirmasi)
        _buildFieldLabel('Ulangi PIN Baru (Konfirmasi)'),
        TextField(
          controller: _aktKonfirmasiPinController,
          keyboardType: TextInputType.number,
          obscureText: _obscureAktPin,
          maxLength: 4,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: _mockupInputDecoration(
            prefixIcon: Icons.verified_user_outlined,
            hintText: '••••',
          ),
        ),
        _buildHelperText('Masukkan ulang 4 angka PIN yang sama'),

        if (_aktivasiError != null) ...[
          const SizedBox(height: 10),
          Text(
            _aktivasiError!,
            style: const TextStyle(color: Colors.red, fontSize: 12),
          ),
        ],
        const SizedBox(height: 18),

        // Tombol Utama: Simpan PIN & Masuk Dashboard
        SizedBox(
          height: 48,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _greenPrimary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: _prosesAktivasiPemilik,
            child: const Text(
              'Simpan PIN & Masuk Dashboard',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  // ==================== MOCKUP 3: ATUR ULANG PIN PEMILIK ====================
  Widget _buildHalamanResetPinPemilik() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Link Kembali ke Login
        Align(
          alignment: Alignment.centerLeft,
          child: InkWell(
            onTap: () => setState(() {
              _resetError = null;
              _halaman = _HalamanAuth.loginUtama;
            }),
            child: const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.arrow_back, size: 16, color: _greenPrimary),
                  SizedBox(width: 6),
                  Text(
                    'Kembali ke Login',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: _greenPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Center(child: _buildSingleLogoIcon()),
        const SizedBox(height: 12),
        const Text(
          'Atur Ulang PIN Pemilik',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w800,
            color: _greenPrimary,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Mandiri Tanpa Menghubungi Pembuat Web',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12.5, color: Colors.black54),
        ),
        const SizedBox(height: 16),

        // Info Box
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _greenTint,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _greenBorder),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.key_outlined, size: 18, color: _greenPrimary),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Masukkan kode pemulihan warung dari buku panduan untuk mengganti PIN secara langsung tanpa bantuan developer.',
                  style: TextStyle(fontSize: 12, height: 1.35, color: Color(0xFF1F2937)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Field 1: Username Pemilik
        _buildFieldLabel('Username Pemilik'),
        TextField(
          controller: _resetUsernameController,
          decoration: _mockupInputDecoration(
            prefixIcon: Icons.person_outline,
            hintText: 'ibu_owner',
          ),
        ),
        _buildHelperText('Masukkan username akun pemilik Anda'),
        const SizedBox(height: 14),

        // Field 2: Kode Pemulihan Warung (Master Code)
        _buildFieldLabel('Kode Pemulihan Warung (Master Code)'),
        TextField(
          controller: _resetMasterCodeController,
          textCapitalization: TextCapitalization.characters,
          decoration: _mockupInputDecoration(
            prefixIcon: Icons.key_outlined,
            hintText: 'WP-2026',
          ),
        ),
        _buildHelperText('Kode rahasia dari halaman belakang buku panduan warung'),
        const SizedBox(height: 14),

        // Field 3: Buat PIN Baru (4 Angka)
        _buildFieldLabel('Buat PIN Baru (4 Angka)'),
        TextField(
          controller: _resetPinBaruController,
          keyboardType: TextInputType.number,
          obscureText: _obscureResetPin,
          maxLength: 4,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: _mockupInputDecoration(
            prefixIcon: Icons.dialpad,
            hintText: '•••• (5678)',
            suffixIcon: IconButton(
              icon: Icon(
                _obscureResetPin ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                size: 20,
                color: Colors.black54,
              ),
              onPressed: () => setState(() => _obscureResetPin = !_obscureResetPin),
            ),
          ),
        ),
        _buildHelperText('Masukkan 4 angka PIN baru yang mudah diingat'),

        if (_resetError != null) ...[
          const SizedBox(height: 10),
          Text(
            _resetError!,
            style: const TextStyle(color: Colors.red, fontSize: 12),
          ),
        ],
        const SizedBox(height: 18),

        // Tombol Utama: Simpan PIN Baru & Masuk
        SizedBox(
          height: 48,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _greenPrimary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: _prosesResetPinPemilik,
            child: const Text(
              'Simpan PIN Baru & Masuk',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }
}