import 'package:flutter/material.dart';
import 'status_badge.dart';

/// FIX 3: Widget yang diekstrak dari dashboard_screen.dart
/// Menampilkan header "Daftar Perangkat" beserta StatusBadge.
/// Diekstrak ke file terpisah agar dashboard_screen.dart lebih ringkas
/// dan widget ini bisa di-reuse di screen lain jika diperlukan.
class SensorListHeader extends StatelessWidget {
  final bool isUsingCache;

  const SensorListHeader({super.key, required this.isUsingCache});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Daftar Perangkat',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          StatusBadge(isUsingCache: isUsingCache),
        ],
      ),
    );
  }
}
