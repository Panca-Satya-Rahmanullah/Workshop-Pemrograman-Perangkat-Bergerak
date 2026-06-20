import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/iot_provider.dart';
import '../../data/services/mock_api_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Preferensi Pengguna',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              return SwitchListTile(
                title: const Text('Dark Mode'),
                subtitle: const Text('Ubah tema aplikasi ke mode gelap'),
                value: themeProvider.isDarkMode,
                secondary: const Icon(Icons.dark_mode),
                onChanged: (val) => themeProvider.toggleTheme(val),
              );
            },
          ),
          
          const Divider(height: 32),
          
          const Text(
            'Developer Options (Pengujian UTS)',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          Consumer<IotProvider>(
            builder: (context, iotProvider, child) {
              return SwitchListTile(
                title: const Text('Simulasi Error API'),
                subtitle: const Text('Matikan API untuk melihat fitur Fallback ke Cached Data atau Error State'),
                value: MockApiService.simulateError, 
                secondary: const Icon(Icons.bug_report, color: Colors.red),
                activeColor: Colors.red,
                onChanged: (val) {
                  iotProvider.toggleApiErrorSimulation(val);
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
