import 'package:flutter_test/flutter_test.dart';
import 'package:groceria/shared/currency.dart';

void main() {
  group('formatRupiah', () {
    test('memakai titik sebagai pemisah ribuan, tanpa desimal', () {
      expect(formatRupiah(0), '0');
      expect(formatRupiah(12345), '12.345');
      expect(formatRupiah(1500000), '1.500.000');
    });

    test('menangani nilai negatif', () {
      expect(formatRupiah(-2500), '-2.500');
    });

    test('membulatkan nilai desimal', () {
      expect(formatRupiah(1999.6), '2.000');
    });

    test('format lengkap menyertakan awalan Rp', () {
      expect(formatRupiahLengkap(12000), 'Rp 12.000');
    });
  });

  group('formatNomorTransaksi', () {
    test('mengisi nol di depan sampai 5 digit', () {
      expect(formatNomorTransaksi(42), 'TRC-00042');
      expect(formatNomorTransaksi(123456), 'TRC-123456');
    });
  });
}
