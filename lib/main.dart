import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'models/app_state.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/prefs_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Muat data lokal terlebih dahulu sebagai fallback cepat
  await AppState.muatMenuDariLokal();
  await AppState.muatFavoritDariLokal();
  await AppState.muatAlamatDariLokal();
  await AppState.muatVoucherDariLokal();

  // Sinkronkan data terbaru dari Cloud Firestore
  await AppState.muatMenuDariFirestore();
  await AppState.muatVoucherDariFirestore();
  await AppState.muatPesananDariFirestore();
  await AppState.muatStatusWarung();
  await AppState.muatTentangKami();

  // Cek apakah sesi login masih aktif (< 3 menit)
  final namaTersimpan = await PrefsService.ambilNamaJikaMasihAktif();

  runApp(MyApp(namaTersimpan: namaTersimpan));
}

class MyApp extends StatelessWidget {
  final String? namaTersimpan;

  const MyApp({super.key, this.namaTersimpan});

  @override
  Widget build(BuildContext context) {
    final nama = namaTersimpan;
    return MaterialApp(
      title: 'Warung Pojok',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF2E7D32),
        scaffoldBackgroundColor: const Color(0xFFF1F8E9),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E7D32),
          primary: const Color(0xFF2E7D32),
          secondary: const Color(0xFF4CAF50),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF2E7D32),
          foregroundColor: Colors.white,
        ),
      ),
      home: nama == null
          ? const LoginScreen()
          : HomeScreen(namaUser: nama),
      routes: {
        '/login': (context) => const LoginScreen(),
      },
    );
  }
}