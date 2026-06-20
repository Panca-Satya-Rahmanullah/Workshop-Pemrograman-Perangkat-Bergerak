import 'package:flutter/material.dart';
import '../../data/models/device_model.dart';

class DetailScreen extends StatelessWidget {
  final DeviceModel device;

  const DetailScreen({super.key, required this.device});

  @override
  Widget build(BuildContext context) {
    /// FIX 4: Menggunakan getter `device.isOn` dan `device.formattedDate`
    /// yang sudah di-precompute di model layer, alih-alih melakukan
    /// komputasi string manipulation dan perbandingan di dalam build().
    final isOn = device.isOn;
    final dateFormatted = device.formattedDate;

    return Scaffold(
      appBar: AppBar(
        title: Text(device.deviceName),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: isOn ? Colors.blue.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isOn ? Icons.power : Icons.power_off,
                size: 80,
                color: isOn ? Colors.blue : Colors.grey,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Status: ${device.status.toUpperCase()}',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: isOn ? Colors.blue : Colors.grey,
              ),
            ),
            const SizedBox(height: 32),
            
            Row(
              children: [
                Expanded(
                  child: _InfoCard(
                    title: 'Temperature',
                    value: '${device.temperature}°C',
                    icon: Icons.thermostat,
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _InfoCard(
                    title: 'Humidity',
                    value: '${device.humidity}%',
                    icon: Icons.water_drop,
                    color: Colors.lightBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            const Divider(),
            const SizedBox(height: 16),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.update, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  'Terakhir diperbarui: $dateFormatted',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _InfoCard({required this.title, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 36),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontSize: 14, color: Colors.grey)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
