import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_page.dart';
import 'dashboard_page.dart';

/// Entry point aplikasi.
/// Mengecek apakah user sudah login (ada token) untuk menentukan
/// halaman awal: Dashboard atau Login.
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  /// Cek apakah token sudah tersimpan di SharedPreferences
  Future<bool> _isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    return token != null && token.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aplikasi Web Saya',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Warna tema utama menggunakan seed color ungu
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C63FF),
          brightness: Brightness.light,
        ),
        // Gunakan Material 3 untuk desain modern
        useMaterial3: true,
        // Font default yang lebih bersih
        fontFamily: 'Segoe UI',
      ),

      // Tentukan halaman awal berdasarkan status login
      home: FutureBuilder<bool>(
        future: _isLoggedIn(),
        builder: (context, snapshot) {
          // Tampilkan loading saat mengecek status login
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(
                  color: Color(0xFF6C63FF),
                ),
              ),
            );
          }

          // Jika sudah login, langsung ke Dashboard
          if (snapshot.data == true) {
            return const DashboardPage();
          }

          // Jika belum login, tampilkan halaman Login
          return const LoginPage();
        },
      ),

      // Definisi named routes untuk navigasi
      routes: {
        '/login': (context) => const LoginPage(),
        '/dashboard': (context) => const DashboardPage(),
      },
    );
  }
}
