import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/providers/theme_provider.dart';
import 'core/storage/local_storage.dart';
import 'login_page.dart';
import 'preferences_page.dart';

/// Halaman Dashboard yang ditampilkan setelah login berhasil.
/// Fitur:
///   - Tombol Logout yang menghapus semua local storage (Tugas 1)
///   - Label "Online Data" dan "Cached Data" (Tugas 2)
///   - Navigasi ke halaman preferensi (Tugas 3)
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    with SingleTickerProviderStateMixin {
  String _token = '';
  String _cachedUsername = '';
  bool _isOnline = true; // Simulasi status koneksi
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _loadData();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  /// Mengambil token dan data yang tersimpan di SharedPreferences (Cached Data).
  /// Mensimulasikan cek online/offline untuk label Online Data.
  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? 'Token tidak ditemukan';
    final username = await LocalStorage.getUsername() ?? '';

    // Simulasikan pengecekan online vs cached
    // Jika ada token tersimpan → Cached Data sudah ada
    // Kita anggap online jika token valid (non-empty)
    final hasOnlineData = token != 'Token tidak ditemukan';

    if (!mounted) return;
    setState(() {
      _token = token;
      _cachedUsername = username;
      _isOnline = hasOnlineData;
    });
    _animController.forward();
  }

  /// Tugas 1: Logout — hapus SEMUA data lokal termasuk login status.
  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Konfirmasi Logout'),
        content: const Text(
          'Anda yakin ingin keluar? Semua data sesi akan dihapus dari perangkat ini.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    // ✅ Tugas 1: Hapus semua login status lokal menggunakan LocalStorage
    await LocalStorage.clearAll();

    if (!mounted) return;

    // Kembali ke halaman login dan hapus semua route sebelumnya
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  /// Navigasi ke halaman Preferensi (Tugas 3).
  void _openPreferences() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PreferencesPage()),
    ).then((_) => _loadData()); // Refresh setelah kembali
  }

  @override
  Widget build(BuildContext context) {
    /// FIX 2: DIHAPUS — `context.watch<ThemeProvider>()` yang sebelumnya ada di sini.
    /// 
    /// SEBELUM (masalah performa):
    ///   final themeProvider = context.watch<ThemeProvider>();
    ///   final isDark = themeProvider.isDarkMode;
    ///   → Menyebabkan SELURUH DashboardPage rebuild setiap kali tema berubah,
    ///     padahal hanya 1 widget kecil (token container) yang butuh isDark.
    ///
    /// SESUDAH (optimasi):
    ///   Menggunakan Consumer<ThemeProvider> hanya di widget yang membutuhkan,
    ///   sehingga widget lain TIDAK ikut rebuild saat tema berubah.
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      // ─── AppBar ─────────────────────────────────────────────────────────
      appBar: AppBar(
        title: const Text(
          'Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF6C63FF),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // Tombol Preferensi
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            tooltip: 'Preferensi',
            onPressed: _openPreferences,
          ),
          // ✅ Tugas 1: Tombol Logout di AppBar
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Logout',
            onPressed: _logout,
          ),
        ],
      ),

      body: FadeTransition(
        opacity: _fadeAnim,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── Selamat Datang ─────────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6C63FF), Color(0xFF9C8FFF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6C63FF).withValues(alpha: 0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_circle_outline_rounded,
                        size: 36,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _cachedUsername.isNotEmpty
                                ? 'Halo, $_cachedUsername!'
                                : 'Selamat Datang!',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Anda berhasil login ke aplikasi.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ─── Tugas 2: Label Online Data & Cached Data ───────────
              const Text(
                'STATUS DATA',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: Color(0xFF9CA3AF),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  // ✅ Label Online Data
                  Expanded(
                    child: _DataStatusCard(
                      label: 'Online Data',
                      description: 'Data diambil dari server API',
                      icon: Icons.cloud_done_rounded,
                      isActive: _isOnline,
                      activeColor: const Color(0xFF10B981),
                      tag: _isOnline ? 'Tersedia' : 'Tidak Tersedia',
                    ),
                  ),
                  const SizedBox(width: 12),
                  // ✅ Label Cached Data
                  Expanded(
                    child: _DataStatusCard(
                      label: 'Cached Data',
                      description: 'Data tersimpan di perangkat',
                      icon: Icons.storage_rounded,
                      isActive: _token != 'Token tidak ditemukan',
                      activeColor: const Color(0xFF6C63FF),
                      tag: _token != 'Token tidak ditemukan'
                          ? 'Ada Cache'
                          : 'Kosong',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ─── Auth Token Card ─────────────────────────────────────
              const Text(
                'INFORMASI SESI',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: Color(0xFF9CA3AF),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                elevation: 3,
                shadowColor: const Color(0xFF6C63FF).withValues(alpha: 0.15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.vpn_key_rounded,
                            color: Color(0xFF6C63FF),
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Auth Token',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF6C63FF),
                            ),
                          ),
                          const Spacer(),
                          // Badge sumber data
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: _isOnline
                                  ? const Color(0xFF10B981).withValues(alpha: 0.12)
                                  : Colors.grey.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              _isOnline ? '● Online Data' : '● Cached Data',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: _isOnline
                                    ? const Color(0xFF10B981)
                                    : Colors.grey,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Consumer<ThemeProvider>(
                        builder: (context, themeProvider, child) {
                          final isDark = themeProvider.isDarkMode;
                          return Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF1F2937)
                                  : const Color(0xFFF5F5FA),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: SelectableText(
                              _token,
                              style: const TextStyle(
                                fontSize: 12,
                                fontFamily: 'monospace',
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // ─── Shortcut Preferensi ─────────────────────────────────
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6C63FF).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.tune_rounded,
                      color: Color(0xFF6C63FF),
                    ),
                  ),
                  title: const Text(
                    'Preferensi',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text('Dark mode, nama pengguna, & lainnya'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  onTap: _openPreferences,
                ),
              ),
              const SizedBox(height: 24),

              // ─── Tugas 1: Tombol Logout utama ─────────────────────────
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: _logout,
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text(
                    'Logout',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFEF4444),
                    side: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Widget: Data Status Card (Tugas 2) ─────────────────────────────────────

class _DataStatusCard extends StatelessWidget {
  final String label;
  final String description;
  final IconData icon;
  final bool isActive;
  final Color activeColor;
  final String tag;

  const _DataStatusCard({
    required this.label,
    required this.description,
    required this.icon,
    required this.isActive,
    required this.activeColor,
    required this.tag,
  });

  @override
  Widget build(BuildContext context) {
    final color = isActive ? activeColor : Colors.grey;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.25), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  tag,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: TextStyle(
              fontSize: 11,
              color: color.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}
