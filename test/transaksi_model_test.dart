import 'package:flutter_test/flutter_test.dart';
import 'package:groceria/models/transaksi.dart';

void main() {
  test('Transaksi.fromDetailJson menerima head string & item int', () {
    final tr = Transaksi.fromDetailJson({
      'transaksi': {
        'id_transaksi': '18',
        'tanggal': '2026-06-16 01:18:37',
        'id_user': '3',
        'total_harga': '24500',
        'diskon': '0',
        'bayar': '30000',
        'kembalian': '5500',
        'poin_didapat': '2',
        'id_pelanggan': null,
        'nama_pelanggan': null,
        'nama_kasir': 'nabil',
      },
      'items': [
        {
          'id_barang': 1,
          'nama_barang': 'Indomie Goreng',
          'jumlah': 7,
          'harga_jual': 3500,
          'subtotal': 24500,
        },
      ],
    });

    expect(tr.idTransaksi, 18);
    expect(tr.totalHarga, 24500);
    expect(tr.grandTotal, 24500);
    expect(tr.bayar, 30000);
    expect(tr.kembalian, 5500);
    expect(tr.items.single.subtotal, 24500);
  });
}
