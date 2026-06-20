import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/iot_provider.dart';
import '../widgets/device_card.dart';
import '../widgets/sensor_error_banner.dart';
import '../widgets/sensor_list_header.dart';
import 'settings_screen.dart';

/// FIX 1, FIX 3, FIX 4: Dashboard screen yang telah dioptimasi.
///
/// Perubahan performa yang diterapkan:
/// - FIX 1: Mengganti `...provider.devices.map().toList()` (eager rendering)
///   dengan `ListView.builder` (lazy loading) sehingga hanya item yang visible
///   di layar yang di-render.
/// - FIX 3: Menggunakan widget yang sudah diekstrak (SensorErrorBanner,
///   SensorListHeader) untuk mengurangi ukuran file dan meningkatkan reusability.
/// - FIX 4: Menggunakan getter `hasErrorWithCache` dari provider
///   alih-alih menulis logika kondisional di dalam build().
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Room Monitor', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
            },
          )
        ],
      ),
      body: Consumer<IotProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.devices.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.warning_amber_rounded, size: 64, color: Colors.redAccent),
                  const SizedBox(height: 16),
                  Text(
                    provider.errorMessage.isNotEmpty 
                        ? provider.errorMessage 
                        : 'Belum ada data sensor',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => provider.fetchData(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba Lagi'),
                  )
                ],
              ),
            );
          }

          /// FIX 1: Menggunakan RefreshIndicator + Column + Expanded(ListView.builder)
          /// alih-alih ListView dengan spread operator `...map()`.
          ///
          /// SEBELUM (masalah performa):
          ///   ListView(children: [
          ///     ...provider.devices.map((device) => DeviceCard(device: device)),
          ///   ])
          ///   → Membuat SEMUA DeviceCard sekaligus meskipun tidak terlihat di layar.
          ///
          /// SESUDAH (optimasi):
          ///   ListView.builder(itemCount: ..., itemBuilder: ...)
          ///   → Hanya membuat DeviceCard yang visible di viewport (lazy rendering).
          ///   Ini sangat penting ketika jumlah sensor bertambah banyak.
          return RefreshIndicator(
            onRefresh: () => provider.fetchData(isRefresh: true),
            child: Column(
              children: [
                /// FIX 3: Header section (error banner + list header) tetap di atas,
                /// tidak ikut di-scroll lazy oleh ListView.builder.
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Column(
                    children: [
                      /// FIX 3 + FIX 4: Menggunakan widget SensorErrorBanner yang sudah
                      /// diekstrak, dan menggunakan getter `hasErrorWithCache` dari provider
                      /// alih-alih menulis logika `errorMessage.isNotEmpty && isUsingCache`
                      /// langsung di dalam build().
                      if (provider.hasErrorWithCache)
                        const SensorErrorBanner(),

                      /// FIX 3: Menggunakan widget SensorListHeader yang sudah diekstrak.
                      SensorListHeader(isUsingCache: provider.isUsingCache),
                    ],
                  ),
                ),

                /// FIX 1: ListView.builder — inti dari lazy loading.
                /// `itemCount` menentukan jumlah total item.
                /// `itemBuilder` hanya dipanggil untuk item yang visible di layar.
                /// Widget di luar viewport TIDAK dibuat, menghemat memori dan CPU.
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: provider.devices.length,
                    itemBuilder: (context, index) {
                      return DeviceCard(device: provider.devices[index]);
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
