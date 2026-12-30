import 'package:flutter/material.dart';
import 'models/app_state.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/prefs_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppState.muatMenuDariLokal();
  await AppState.muatFavoritDariLokal();
  await AppState.muatAlamatDariLokal();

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
      // Kalau masih aktif (< 3 menit) langsung ke HomeScreen, kalau tidak ke LoginScreen
      home: nama == null
          ? const LoginScreen()
          : HomeScreen(namaUser: nama),
      routes: {
        '/login': (context) => const LoginScreen(),
      },
    );
  }
}