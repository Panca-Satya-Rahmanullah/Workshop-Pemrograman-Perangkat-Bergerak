import 'dart:convert';
import 'package:http/http.dart' as http;

/// Service class untuk menangani semua request ke API.
/// Memisahkan logic API dari UI agar kode lebih bersih dan mudah di-maintain.
class ApiService {
  // Base URL API
  static const String _baseUrl = 'https://example.com/api';

  /// Melakukan login ke API dengan email dan password.
  ///
  /// Mengembalikan Map berisi response dari server.
  /// Throws [Exception] jika terjadi error jaringan atau server.
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    // Endpoint login
    final url = Uri.parse('$_baseUrl/login');

    try {
      // Kirim POST request dengan body JSON
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      // Decode response body dari JSON
      final responseData = jsonDecode(response.body) as Map<String, dynamic>;

      // Cek HTTP status code
      if (response.statusCode == 200) {
        return responseData;
      } else {
        // Ambil pesan error dari response, atau gunakan default
        final message =
            responseData['message'] ?? 'Login gagal. Silakan coba lagi.';
        throw Exception(message);
      }
    } on http.ClientException {
      // Error koneksi (timeout, no internet, dll)
      throw Exception(
          'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.');
    } on FormatException {
      // Response bukan JSON valid
      throw Exception('Response dari server tidak valid.');
    } catch (e) {
      // Re-throw jika sudah berupa Exception dari blok di atas
      if (e is Exception) rethrow;
      // Error tak terduga lainnya
      throw Exception('Terjadi kesalahan: $e');
    }
  }
}
