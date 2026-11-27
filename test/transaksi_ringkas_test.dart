import 'package:flutter_test/flutter_test.dart';
import 'package:groceria/models/transaksi.dart';

void main() {
  test('TransaksiRingkas.fromJson menerima numerik string', () {
    final t = TransaksiRingkas.fromJson({
      'id_transaksi': '18',
      'tanggal': '2026-06-16 01:18:37',
      'total_harga': '24500',
      'diskon': '0',
      'bayar': '30000',
      'kembalian': '5500',
      'poin_didapat': '2',
      'id_pelanggan': null,
      'nama_pelanggan': null,
      'nama_kasir': 'nabil',
      'jumlah_item': 7,
    });
    expect(t.idTransaksi, 18);
    expect(t.totalHarga, 24500);
    expect(t.jumlahItem, 7);
    expect(t.namaKasir, 'nabil');
  });
}
