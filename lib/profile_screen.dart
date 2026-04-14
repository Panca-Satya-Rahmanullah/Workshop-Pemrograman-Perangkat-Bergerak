import 'package:flutter/material.dart';
import '../../core/storage/local_storage.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _controller =
      TextEditingController();
  String savedUsername = '';

  @override
  void initState() {
    super.initState();
    loadUsername();
  }

  Future<void> loadUsername() async {
    final username = await LocalStorage.getUsername();
    setState(() {
      savedUsername = username ?? 'Belum ada data';
    });
  }

  Future<void> saveUsername() async {
    await LocalStorage.saveUsername(_controller.text);
    loadUsername();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Local Storage Demo'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Masukkan username',
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: saveUsername,
              child: const Text('Simpan'),
            ),
            const SizedBox(height: 16),
            Text('Username tersimpan: $savedUsername'),
          ],
        ),
      ),
    );
  }
}