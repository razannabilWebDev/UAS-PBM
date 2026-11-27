import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api_client.dart';
import '../../core/app_config.dart';
import '../../shared/validators.dart';
import 'password_reset_repository.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    super.key,
    required this.repo,
    required this.apiClient,
  });

  final PasswordResetRepository repo;
  final ApiClient apiClient;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  int _step = 0; // 0=email, 1=OTP, 2=password baru
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  String _resetToken = '';
  bool _loading = false;
  String? _error;
  String? _info;

  void _setError(dynamic e) {
    final message = e.toString().replaceFirst('ApiException: ', '');
    if (message.toLowerCase().contains('jaringan') ||
        message.toLowerCase().contains('network') ||
        message.toLowerCase().contains('connection')) {
      _error =
          'Tidak dapat terhubung ke server (${AppConfig.baseUrl}). '
          'Periksa koneksi internet & alamat server di Pengaturan. '
          'Detail: $message';
    } else {
      _error = message;
    }
  }

  Future<void> _retry() async {
    if (_step == 0) {
      await _requestOtp();
    } else if (_step == 1) {
      await _verifyOtp();
    } else {
      await _reset();
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _requestOtp() async {
    final emailError = Validators.email(_emailController.text);
    if (emailError != null) {
      setState(() => _error = emailError);
      return;
    }
    final email = _emailController.text.trim();
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await widget.repo.requestOtp(email);
      if (!mounted) return;
      setState(() {
        _step = 1;
        _info = 'Kode OTP telah dikirim ke $email. Berlaku 5 menit.';
      });
    } catch (e) {
      if (!mounted) return;
      _setError(e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _verifyOtp() async {
    final otpError = Validators.otp(_otpController.text);
    if (otpError != null) {
      setState(() => _error = otpError);
      return;
    }
    final otp = _otpController.text.trim();
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await widget.repo.verifyOtp(
        email: _emailController.text.trim(),
        otp: otp,
      );
      if (!mounted) return;
      setState(() {
        _resetToken = result['reset_token']?.toString() ?? '';
        _step = 2;
        _info = 'OTP terverifikasi. Masukkan password baru.';
      });
    } catch (e) {
      if (!mounted) return;
      _setError(e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _reset() async {
    final password = _passwordController.text;
    final passError = Validators.password(password);
    if (passError != null) {
      setState(() => _error = passError);
      return;
    }
    if (password != _confirmController.text) {
      setState(() => _error = 'Konfirmasi password tidak cocok.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await widget.repo.resetPassword(
        email: _emailController.text.trim(),
        resetToken: _resetToken,
        password: password,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password berhasil diubah. Silakan login.')),
      );
      context.go('/login');
    } catch (e) {
      if (!mounted) return;
      _setError(e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lupa Password'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/login'),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  for (var i = 0; i < 3; i++) ...[
                    Expanded(
                      child: Container(
                        height: 6,
                        decoration: BoxDecoration(
                          color: i <= _step
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                    if (i < 2) const SizedBox(width: 6),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              Text('Server: ${AppConfig.baseUrl}',
                  style: const TextStyle(fontSize: 11, color: Colors.grey)),
              const SizedBox(height: 24),
              Text(
                _step == 0
                    ? 'Masukkan email akun Anda'
                    : _step == 1
                        ? 'Masukkan kode OTP'
                        : 'Buat password baru',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              if (_info != null)
                Text(_info!, style: const TextStyle(color: Colors.green)),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_error!,
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.error)),
                      Row(
                        children: [
                          TextButton(
                            onPressed: _loading ? null : _retry,
                            child: const Text('Coba lagi'),
                          ),
                          TextButton(
                            onPressed: () async {
                              await context.push('/settings');
                              widget.apiClient.refreshBaseUrl();
                              if (mounted) setState(() {});
                            },
                            child: const Text('Ubah alamat server'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 24),
              if (_step == 0) ...[
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email_outlined),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _loading ? null : _requestOtp,
                  child: _loading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Kirim OTP'),
                ),
              ] else if (_step == 1) ...[
                TextField(
                  controller: _otpController,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: const InputDecoration(
                    labelText: 'Kode OTP (6 digit)',
                    prefixIcon: Icon(Icons.pin_outlined),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _loading ? null : _verifyOtp,
                  child: _loading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Verifikasi'),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _step = 0;
                    _error = null;
                  }),
                  child: const Text('Kirim ulang OTP'),
                ),
              ] else ...[
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password baru',
                    prefixIcon: Icon(Icons.lock_outline),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _confirmController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Ulangi password',
                    prefixIcon: Icon(Icons.lock_outline),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _loading ? null : _reset,
                  child: _loading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Simpan Password'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
