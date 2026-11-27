import 'package:flutter_test/flutter_test.dart';
import 'package:groceria/models/user.dart';

void main() {
  test('AppUser.fromJson menerima id_user string dari user.php', () {
    final u = AppUser.fromJson({
      'id_user': '99',
      'username': 'uji',
      'email': 'uji@example.com',
      'role': 'kasir',
    });
    expect(u.idUser, 99);
    expect(u.isKasir, true);
    expect(u.isAdmin, false);
  });

  test('AppUser.fromJson menerima id_user number dari login/me', () {
    final u = AppUser.fromJson({
      'id_user': 2,
      'username': 'admin2',
      'email': 'admin2@gmail.com',
      'role': 'admin',
    });
    expect(u.idUser, 2);
    expect(u.isAdmin, true);
  });
}
