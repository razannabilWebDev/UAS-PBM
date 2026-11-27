import 'package:groceria/core/api_client.dart';
import 'package:groceria/models/barang.dart';
import 'package:groceria/models/pelanggan.dart';
import 'package:groceria/models/transaksi.dart';
export 'package:groceria/models/transaksi.dart' show TransaksiRingkas;

class KasirRepository {
  KasirRepository(this._api);

  final ApiClient _api;

  /// Cari barang aktif untuk keranjang kasir (`?cari=`).
  Future<List<Barang>> cariBarang(String query) {
    return _api.get<List<Barang>>(
      '/transaksi.php',
      queryParameters: {'cari': query},
      parser: (data) => (data as List<dynamic>)
          .map((e) => Barang.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<List<Pelanggan>> listPelanggan() {
    return _api.get<List<Pelanggan>>(
      '/pelanggan.php',
      parser: (data) => (data as List<dynamic>)
          .map((e) => Pelanggan.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Riwayat transaksi. Backend membatasi kasir hanya ke transaksinya sendiri.
  Future<List<TransaksiRingkas>> listTransaksi() {
    return _api.get<List<TransaksiRingkas>>(
      '/transaksi.php',
      parser: (data) => (data as List<dynamic>)
          .map((e) => TransaksiRingkas.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<Transaksi> detail(int id) {
    return _api.get<Transaksi>(
      '/transaksi.php',
      queryParameters: {'id': id},
      parser: (data) => Transaksi.fromDetailJson(data as Map<String, dynamic>),
    );
  }

  /// Backend yang menghitung poin & mengurangi stok.
  Future<Map<String, dynamic>> createTransaksi({
    required List<Map<String, dynamic>> items,
    int? idPelanggan,
    required int totalHarga,
    required int diskon,
    required int bayar,
    required int kembalian,
    required bool tukarPoin,
  }) {
    final body = <String, dynamic>{
      'items': items,
      'total_harga': totalHarga,
      'diskon': diskon,
      'bayar': bayar,
      'kembalian': kembalian,
      'tukar_poin': tukarPoin,
    };
    if (idPelanggan != null) body['id_pelanggan'] = idPelanggan;
    return _api.post<Map<String, dynamic>>(
      '/transaksi.php',
      body: body,
      parser: (data) => data as Map<String, dynamic>,
    );
  }
}
