/// `user.php` mengembalikan `id_user` sebagai string (mysqli fetch_all tanpa
/// cast); endpoint login/me mengembalikan number. Parser ini menerima keduanya.
int _asInt(dynamic value) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

class AppUser {
  const AppUser({
    required this.idUser,
    required this.username,
    required this.email,
    required this.role,
  });

  final int idUser;
  final String username;
  final String email;
  final String role;

  bool get isAdmin => role == 'admin';
  bool get isKasir => role == 'kasir';

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      idUser: _asInt(json['id_user']),
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
    );
  }
}
