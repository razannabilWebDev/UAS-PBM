import 'package:groceria/core/api_client.dart';
import 'package:groceria/core/api_exception.dart';
import 'package:groceria/core/token_storage.dart';
import 'package:groceria/models/user.dart';

/// Alur autentikasi: login, validasi sesi (/auth/me), dan logout.
class AuthRepository {
  AuthRepository(this._api, this._storage, this._onUserChanged);

  final ApiClient _api;
  final TokenStorage _storage;
  final void Function(AppUser? user) _onUserChanged;

  /// Login → simpan token + data user → validasi lewat /auth/me.
  Future<AppUser> login({
    required String username,
    required String password,
  }) async {
    final data = await _api.post<dynamic>(
      '/auth/login.php',
      body: {'username': username.trim(), 'password': password},
      parser: (data) => data,
    );

    final envelope = data as Map<String, dynamic>;
    final token = envelope['token']?.toString() ?? '';
    final userJson = (envelope['user'] as Map<String, dynamic>?) ?? {};
    final user = AppUser.fromJson(userJson);

    if (token.isEmpty) {
      throw const ApiException('Token login tidak diterima dari server.');
    }

    await _storage.saveSession(
      token: token,
      idUser: user.idUser,
      username: user.username,
      role: user.role,
    );
    _onUserChanged(user);
    return user;
  }

  /// Ambil user aktif dari /auth/me. Dipakai saat startup & setelah login
  /// supaya guard role selalu sinkron dengan server.
  Future<AppUser> fetchMe() async {
    final json = await _api.get<dynamic>(
      '/auth/me.php',
      parser: (data) => data,
    );
    final user = AppUser.fromJson(json as Map<String, dynamic>);
    await _storage.saveSession(
      token: (await _storage.readToken()) ?? '',
      idUser: user.idUser,
      username: user.username,
      role: user.role,
    );
    _onUserChanged(user);
    return user;
  }

  Future<void> logout() async {
    try {
      await _api.post<dynamic>(
        '/auth/logout.php',
        parser: (data) => data,
      );
    } on ApiException catch (_) {
      // Tetap hapus sesi lokal walau server error / token sudah expired.
    }
    await _storage.clear();
    _onUserChanged(null);
  }
}
