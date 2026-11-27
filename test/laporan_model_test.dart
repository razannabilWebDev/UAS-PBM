import 'package:flutter_test/flutter_test.dart';
import 'package:groceria/models/laporan.dart';

void main() {
  test('LaporanPenjualan.fromJson membaca ringkasan & chart', () {
    final l = LaporanPenjualan.fromJson({
      'total_pendapatan': '24500',
      'total_keuntungan': '4500',
      'total_transaksi': 2,
      'total_item_terjual': 7,
      'chart': {'labels': ['16 Jun', '17 Jun'], 'values': [24500, 10000]},
      'produk_terlaris': [
        {
          'nama_barang': 'Indomie Goreng',
          'total_terjual': '7',
          'total_pendapatan': '24500',
        },
      ],
      'periode': {'awal': '', 'akhir': ''},
    });
    expect(l.totalPendapatan, 24500);
    expect(l.totalKeuntungan, 4500);
    expect(l.totalTransaksi, 2);
    expect(l.values, [24500, 10000]);
    expect(l.produkTerlaris.single.totalTerjual, 7);
  });
}
