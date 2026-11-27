import 'package:flutter_test/flutter_test.dart';
import 'package:groceria/shared/async_state.dart';
import 'package:groceria/shared/validators.dart';

void main() {
  group('Validators', () {
    test('email menolak format salah & menerima format benar', () {
      expect(Validators.email('admin2@gmail.com'), isNull);
      expect(Validators.email('admin2'), isNotNull);
      expect(Validators.email('a@b'), isNotNull);
    });

    test('username minimal 3 karakter', () {
      expect(Validators.username('ab'), isNotNull);
      expect(Validators.username('kasir2'), isNull);
    });

    test('password minimal 6 karakter', () {
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password('admin123'), isNull);
    });

    test('OTP tepat 6 digit angka', () {
      expect(Validators.otp('12345'), isNotNull);
      expect(Validators.otp('12a456'), isNotNull);
      expect(Validators.otp('123456'), isNull);
    });

    test('positiveInt vs nonNegativeInt', () {
      expect(Validators.positiveInt('0'), isNotNull);
      expect(Validators.positiveInt('1'), isNull);
      expect(Validators.nonNegativeInt('0'), isNull);
      expect(Validators.nonNegativeInt('-1'), isNotNull);
    });
  });

  test('cleanError menghapus prefix teknis', () {
    expect(cleanError('ApiException(500): Gagal memperbarui'), 'Gagal memperbarui');
    expect(cleanError('ApiException: Token tidak ditemukan.'), 'Token tidak ditemukan.');
    expect(cleanError('FlutterError: boom'), 'boom');
  });
}
