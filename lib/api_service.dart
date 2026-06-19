/// Service class untuk menangani autentikasi secara LOKAL (tanpa server).
/// Data pengguna disimpan sebagai konstanta di dalam aplikasi.
class ApiService {
  // ─── Akun lokal yang terdaftar ───────────────────────────────────────────
  // Email    : admin@lokal.com
  // Password : admin123
  static const _localUsers = [
    {
      'email': 'admin@lokal.com',
      'password': 'admin123',
      'name': 'Admin',
      'token': 'local-token-admin-abc123xyz',
    },
  ];

  /// Melakukan login secara lokal (tanpa koneksi internet).
  ///
  /// Mengembalikan Map berisi status, token, message, dan name.
  /// Throws [Exception] jika email/password tidak cocok.
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    // Simulasi delay jaringan agar UX terasa realistis
    await Future.delayed(const Duration(milliseconds: 600));

    // Cari user yang cocok
    final match = _localUsers.where(
      (u) =>
          u['email'] == email.trim().toLowerCase() &&
          u['password'] == password,
    );

    if (match.isNotEmpty) {
      final user = match.first;
      return {
        'status': true,
        'message': 'Login berhasil! Selamat datang, ${user['name']}.',
        'token': user['token'],
        'name': user['name'],
      };
    }

    // Kredensial salah
    return {
      'status': false,
      'message': 'Email atau password salah. Silakan coba lagi.',
    };
  }
}
