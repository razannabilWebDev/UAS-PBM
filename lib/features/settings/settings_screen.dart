import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api_client.dart';
import '../../core/app_config.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.apiClient});

  final ApiClient apiClient;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _controller;
  String? _error;
  String? _saved;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: AppConfig.baseUrl);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final value = _controller.text.trim();
    if (value.isEmpty) {
      setState(() => _error = 'Base URL tidak boleh kosong.');
      return;
    }
    if (!value.startsWith('http://') && !value.startsWith('https://')) {
      setState(() => _error = 'Awali dengan http:// atau https://');
      return;
    }
    try {
      await AppConfig.setBaseUrl(value);
      widget.apiClient.refreshBaseUrl();
      if (!mounted) return;
      setState(() {
        _error = null;
        _saved = value;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Base URL disimpan.')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan Server'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Alamat API Groceria',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Contoh: https://xxxx.trycloudflare.com/groceria/api\n'
              'atau http://10.0.2.2/groceria/api untuk emulator.\n'
              'Catatan: jangan pakai localhost di HP fisik.',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Base URL',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.link),
              ),
              keyboardType: TextInputType.url,
              autocorrect: false,
            ),
            const SizedBox(height: 16),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(_error!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
            if (_saved != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text('Tersimpan: $_saved',
                    style: const TextStyle(color: Colors.green)),
              ),
            FilledButton(
              onPressed: _save,
              child: const Text('Simpan'),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text('Base URL aktif: ${AppConfig.baseUrl}'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
