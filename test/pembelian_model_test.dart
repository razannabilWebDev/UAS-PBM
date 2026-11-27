import 'package:flutter_test/flutter_test.dart';
import 'package:groceria/models/pembelian.dart';

void main() {
  group('Pembelian.fromDetailJson', () {
    test('menerima field detail bertipe string dari mysqli fetch_all', () {
      final parsed = Pembelian.fromDetailJson({
        'pembelian': {
          'id_pembelian': 12,
          'tanggal': '2026-11-27 21:28:51',
          'id_supplier': 4,
          'nama_supplier': 'CV Berkah Jaya',
          'total_pembelian': 1000,
        },
        'items': [
          {
            'id_barang': '12',
            'nama_barang': 'Momogi Cokelat',
            'jumlah': '1',
            'harga_beli': '1000',
            'subtotal': '1000',
          },
        ],
      });

      expect(parsed.idPembelian, 12);
      expect(parsed.items.single.idBarang, 12);
      expect(parsed.items.single.jumlah, 1);
      expect(parsed.items.single.hargaBeli, 1000);
      expect(parsed.items.single.subtotal, 1000);
      expect(parsed.totalPembelian, 1000);
    });

    test('tetap menerima field bertipe num', () {
      final parsed = Pembelian.fromDetailJson({
        'pembelian': {
          'id_pembelian': 13,
          'total_pembelian': 500,
        },
        'items': [
          {
            'id_barang': 12,
            'jumlah': 2,
            'harga_beli': 250,
            'subtotal': 500,
          },
        ],
      });
      expect(parsed.items.single.subtotal, 500);
    });
  });
}
