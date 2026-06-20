import 'package:flutter/material.dart';

class StatusBadge extends StatelessWidget {
  final bool isUsingCache;

  const StatusBadge({super.key, required this.isUsingCache});

  @override
  Widget build(BuildContext context) {
    final color = isUsingCache ? Colors.orange : Colors.green;
    final text = isUsingCache ? 'Cached Data' : 'Online Data';
    final icon = isUsingCache ? Icons.cloud_off : Icons.cloud_done;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
