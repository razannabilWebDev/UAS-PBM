import 'package:groceria/core/api_client.dart';
import 'package:groceria/models/user.dart';

/// Kelola pengguna (admin only di backend).
class UserRepository {
  UserRepository(this._api);

  final ApiClient _api;

  Future<List<AppUser>> list() {
    return _api.get<List<AppUser>>(
      '/user.php',
      parser: (data) => (data as List<dynamic>)
          .map((e) => AppUser.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Tambah user lewat endpoint register (admin only).
  Future<AppUser> create({
    required String email,
    required String username,
    required String password,
    required String role,
  }) {
    return _api.post<AppUser>(
      '/auth/register.php',
      body: {
        'email': email.trim(),
        'username': username.trim(),
        'password': password,
        'role': role,
      },
      parser: (data) => AppUser.fromJson(data as Map<String, dynamic>),
    );
  }

  /// Edit email/username/role (password tidak bisa diubah lewat endpoint ini).
  Future<AppUser> update({
    required int idUser,
    required String email,
    required String username,
    required String role,
  }) {
    return _api.put<AppUser>(
      '/user.php',
      body: {
        'id_user': idUser,
        'email': email.trim(),
        'username': username.trim(),
        'role': role,
      },
      parser: (data) => AppUser.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<void> delete(int id) async {
    await _api.delete<dynamic>(
      '/user.php?id=$id',
      parser: (data) => data,
    );
  }
}
