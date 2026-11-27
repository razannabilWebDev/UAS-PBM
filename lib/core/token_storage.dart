import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Menyimpan token Bearer dan data sesi (username/role) dengan aman.
class TokenStorage {
  TokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _tokenKey = 'auth_token';
  static const _usernameKey = 'auth_username';
  static const _roleKey = 'auth_role';
  static const _userIdKey = 'auth_id_user';

  Future<String?> readToken() => _storage.read(key: _tokenKey);

  Future<void> saveSession({
    required String token,
    required int idUser,
    required String username,
    required String role,
  }) async {
    await Future.wait([
      _storage.write(key: _tokenKey, value: token),
      _storage.write(key: _userIdKey, value: idUser.toString()),
      _storage.write(key: _usernameKey, value: username),
      _storage.write(key: _roleKey, value: role),
    ]);
  }

  Future<String?> readRole() => _storage.read(key: _roleKey);

  Future<String?> readUsername() => _storage.read(key: _usernameKey);

  Future<int?> readUserId() async {
    final value = await _storage.read(key: _userIdKey);
    return value == null ? null : int.tryParse(value);
  }

  Future<bool> isLoggedIn() async => (await readToken()) != null;

  Future<void> clear() async {
    await Future.wait([
      _storage.delete(key: _tokenKey),
      _storage.delete(key: _userIdKey),
      _storage.delete(key: _usernameKey),
      _storage.delete(key: _roleKey),
    ]);
  }
}
