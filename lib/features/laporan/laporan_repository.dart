import 'package:groceria/core/api_client.dart';
import 'package:groceria/models/laporan.dart';

/// Laporan penjualan — admin only di backend.
class LaporanRepository {
  LaporanRepository(this._api);

  final ApiClient _api;

  /// Kosongkan tanggal untuk mengambil seluruh periode.
  Future<LaporanPenjualan> fetch({String? awal, String? akhir}) {
    final params = <String, dynamic>{};
    if (awal != null && awal.isNotEmpty) params['tanggal_awal'] = awal;
    if (akhir != null && akhir.isNotEmpty) params['tanggal_akhir'] = akhir;
    return _api.get<LaporanPenjualan>(
      '/laporan.php',
      queryParameters: params.isEmpty ? null : params,
      parser: (data) => LaporanPenjualan.fromJson(data as Map<String, dynamic>),
    );
  }
}
