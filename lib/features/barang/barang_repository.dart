import 'package:groceria/core/api_client.dart';
import 'package:groceria/models/barang.dart';

/// CRUD barang. Endpoint tulis dibatasi role 'admin' di backend.
class BarangRepository {
  BarangRepository(this._api);

  final ApiClient _api;

  Future<List<Barang>> list({String? query}) {
    return _api.get<List<Barang>>(
      '/barang.php',
      queryParameters: query == null || query.trim().isEmpty
          ? null
          : {'q': query.trim()},
      parser: (data) => (data as List<dynamic>)
          .map((e) => Barang.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<Barang> detail(int id) {
    return _api.get<Barang>(
      '/barang.php',
      queryParameters: {'id': id},
      parser: (data) => Barang.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<Barang> create(Map<String, dynamic> body) {
    return _api.post<Barang>(
      '/barang.php',
      body: body,
      parser: (data) => Barang.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<Barang> update(Map<String, dynamic> body) {
    return _api.put<Barang>(
      '/barang.php',
      body: body,
      parser: (data) => Barang.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<void> delete(int id) async {
    await _api.delete<dynamic>(
      '/barang.php?id=$id',
      parser: (data) => data,
    );
  }
}
