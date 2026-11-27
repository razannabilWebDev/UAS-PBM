import 'package:groceria/core/api_client.dart';
import 'package:groceria/models/barang.dart';
import 'package:groceria/models/pembelian.dart';
import 'package:groceria/models/supplier.dart';

/// Modul pembelian supplier (restock). Endpoint tulis admin-only di backend.
class PembelianRepository {
  PembelianRepository(this._api);

  final ApiClient _api;

  Future<List<Supplier>> listSupplier() {
    return _api.get<List<Supplier>>(
      '/supplier.php',
      parser: (data) => (data as List<dynamic>)
          .map((e) => Supplier.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<List<Barang>> listBarang() {
    return _api.get<List<Barang>>(
      '/barang.php',
      parser: (data) => (data as List<dynamic>)
          .map((e) => Barang.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<List<Pembelian>> list() {
    return _api.get<List<Pembelian>>(
      '/pembelian.php',
      parser: (data) => (data as List<dynamic>)
          .map((e) => Pembelian.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<Pembelian> detail(int id) {
    return _api.get<Pembelian>(
      '/pembelian.php',
      queryParameters: {'id': id},
      parser: (data) => Pembelian.fromDetailJson(data as Map<String, dynamic>),
    );
  }

  /// Kirim pembelian. Backend yang menghitung total & menambah stok.
  Future<Map<String, dynamic>> create({
    required int idSupplier,
    required List<Map<String, dynamic>> items,
  }) {
    return _api.post<Map<String, dynamic>>(
      '/pembelian.php',
      body: {'id_supplier': idSupplier, 'items': items},
      parser: (data) => data as Map<String, dynamic>,
    );
  }
}
