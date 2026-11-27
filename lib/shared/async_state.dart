import 'package:flutter/material.dart';

/// Loading state seragam untuk semua halaman.
class AppLoading extends StatelessWidget {
  const AppLoading({super.key, this.message = 'Memuat data...'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 12),
          Text(message, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}

/// Error state seragam + tombol coba lagi.
class AppError extends StatelessWidget {
  const AppError({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline,
                size: 40, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.error, fontSize: 13),
            ),
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed: onRetry,
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Empty state seragam.
class AppEmpty extends StatelessWidget {
  const AppEmpty({
    super.key,
    this.icon = Icons.inbox_outlined,
    required this.message,
  });

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 40, color: Theme.of(context).disabledColor),
          const SizedBox(height: 12),
          Text(message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}

/// Bersihkan pesan error dari prefix teknis agar ramah pengguna.
String cleanError(Object e) {
  var text = e.toString();
  text = text.replaceFirst(RegExp(r'^ApiException\(\d+\):\s*'), '');
  text = text.replaceFirst('ApiException: ', '');
  text = text.replaceFirst(RegExp(r'^\w+(Exception|Error):\s*'), '');
  return text.trim().isEmpty ? 'Terjadi kesalahan.' : text;
}
