import 'package:flutter/material.dart';

/// FIX 3: Widget yang diekstrak dari dashboard_screen.dart
/// Menampilkan banner error ketika data berasal dari cache lokal.
/// Diekstrak ke file terpisah untuk mengurangi ukuran file dashboard
/// dan meningkatkan reusability serta readability.
class SensorErrorBanner extends StatelessWidget {
  const SensorErrorBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.withOpacity(0.3)),
      ),
      child: const Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red, size: 20),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              "Koneksi gagal. Menampilkan data dari Cache lokal.",
              style: TextStyle(color: Colors.red, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
