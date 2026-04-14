import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/providers/theme_provider.dart';
import 'core/storage/local_storage.dart';
import 'login_page.dart';
import 'dashboard_page.dart';

/// Entry point aplikasi.
/// Menggunakan MultiProvider agar ThemeProvider tersedia di seluruh widget tree.
void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  /// Cek apakah token sudah tersimpan di SharedPreferences.
  Future<bool> _isLoggedIn() async {
    final token = await LocalStorage.getAuthToken();
    return token != null && token.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    // Dengarkan perubahan ThemeProvider untuk dark/light mode
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp(
      title: 'Aplikasi Web Saya',
      debugShowCheckedModeBanner: false,

      // ─── Light Theme ────────────────────────────────────────────────────
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C63FF),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Segoe UI',
      ),

      // ─── Dark Theme ─────────────────────────────────────────────────────
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C63FF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: 'Segoe UI',
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        cardColor: const Color(0xFF1E293B),
      ),

      // ThemeMode dikontrol oleh ThemeProvider (dark mode preference Tugas 3)
      themeMode: themeProvider.themeMode,

      // ─── Halaman awal berdasarkan status login ──────────────────────────
      home: FutureBuilder<bool>(
        future: _isLoggedIn(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
              ),
            );
          }

          if (snapshot.data == true) {
            return const DashboardPage();
          }

          return const LoginPage();
        },
      ),

      routes: {
        '/login': (context) => const LoginPage(),
        '/dashboard': (context) => const DashboardPage(),
      },
    );
  }
}
