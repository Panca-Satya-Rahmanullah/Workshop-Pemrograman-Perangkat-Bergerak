import 'package:flutter/material.dart';
import '../storage/local_storage.dart';

/// Provider untuk mengelola tema aplikasi (dark/light mode).
/// Menyimpan preferensi ke SharedPreferences via LocalStorage.
class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;

  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  ThemeProvider() {
    _loadTheme();
  }

  /// Memuat preferensi tema dari local storage saat startup.
  Future<void> _loadTheme() async {
    _isDarkMode = await LocalStorage.getDarkMode();
    notifyListeners();
  }

  /// Toggle tema dan simpan preferensi ke local storage.
  Future<void> toggleTheme(bool value) async {
    _isDarkMode = value;
    await LocalStorage.saveDarkMode(value);
    notifyListeners();
  }
}
