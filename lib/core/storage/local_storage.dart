import 'package:shared_preferences/shared_preferences.dart';

/// Kelas utama untuk mengelola penyimpanan lokal menggunakan SharedPreferences.
/// Menyediakan method untuk menyimpan & membaca: username, login status,
/// dark mode preference, dan auth token.
class LocalStorage {
  static const _keyUsername = 'username';
  static const _keyIsLoggedIn = 'is_logged_in';
  static const _keyDarkMode = 'dark_mode';
  static const _keyAuthToken = 'auth_token';

  // ─── Username ───────────────────────────────────────────────────────────────

  static Future<void> saveUsername(String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUsername, username);
  }

  static Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUsername);
  }

  // ─── Login Status ────────────────────────────────────────────────────────────

  static Future<void> saveLoginStatus(bool status) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, status);
  }

  static Future<bool> getLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  // ─── Dark Mode Preference ─────────────────────────────────────────────────

  static Future<void> saveDarkMode(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDarkMode, isDark);
  }

  static Future<bool> getDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyDarkMode) ?? false;
  }

  // ─── Auth Token ───────────────────────────────────────────────────────────

  static Future<void> saveAuthToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyAuthToken, token);
  }

  static Future<String?> getAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyAuthToken);
  }

  // ─── Hapus Semua Data ────────────────────────────────────────────────────

  /// Menghapus semua data lokal (digunakan saat logout).
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
