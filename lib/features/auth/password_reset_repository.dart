import 'package:groceria/core/api_client.dart';

/// Alur lupa password: minta OTP → verifikasi → password baru.
class PasswordResetRepository {
  PasswordResetRepository(this._api);

  final ApiClient _api;

  Future<Map<String, dynamic>> requestOtp(String email) {
    return _api.post<Map<String, dynamic>>(
      '/auth/forgot_password.php',
      body: {'email': email.trim()},
      parser: (data) => data as Map<String, dynamic>,
    );
  }

  Future<Map<String, dynamic>> verifyOtp({
    required String email,
    required String otp,
  }) {
    return _api.post<Map<String, dynamic>>(
      '/auth/verify_otp.php',
      body: {'email': email.trim(), 'otp': otp.trim()},
      parser: (data) => data as Map<String, dynamic>,
    );
  }

  Future<void> resetPassword({
    required String email,
    required String resetToken,
    required String password,
  }) async {
    await _api.post<dynamic>(
      '/auth/reset_password.php',
      body: {
        'email': email.trim(),
        'reset_token': resetToken,
        'password': password,
      },
      parser: (data) => data,
    );
  }
}
