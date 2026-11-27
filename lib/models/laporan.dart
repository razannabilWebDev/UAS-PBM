int _asInt(dynamic value) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

class ProdukTerlaris {
  const ProdukTerlaris({
    required this.namaBarang,
    required this.totalTerjual,
    required this.totalPendapatan,
  });

  final String namaBarang;
  final int totalTerjual;
  final int totalPendapatan;

  factory ProdukTerlaris.fromJson(Map<String, dynamic> json) {
    return ProdukTerlaris(
      namaBarang: json['nama_barang']?.toString() ?? '',
      totalTerjual: _asInt(json['total_terjual']),
      totalPendapatan: _asInt(json['total_pendapatan']),
    );
  }
}

class LaporanPenjualan {
  const LaporanPenjualan({
    required this.totalPendapatan,
    required this.totalKeuntungan,
    required this.totalTransaksi,
    required this.totalItemTerjual,
    required this.labels,
    required this.values,
    required this.produkTerlaris,
    required this.periodeAwal,
    required this.periodeAkhir,
  });

  final int totalPendapatan;
  final int totalKeuntungan;
  final int totalTransaksi;
  final int totalItemTerjual;
  final List<String> labels;
  final List<int> values;
  final List<ProdukTerlaris> produkTerlaris;
  final String periodeAwal;
  final String periodeAkhir;

  factory LaporanPenjualan.fromJson(Map<String, dynamic> json) {
    final chart = (json['chart'] as Map<String, dynamic>?) ?? {};
    final rawLabels = (chart['labels'] as List<dynamic>?) ?? [];
    final rawValues = (chart['values'] as List<dynamic>?) ?? [];
    final rawProduk = (json['produk_terlaris'] as List<dynamic>?) ?? [];
    final periode = (json['periode'] as Map<String, dynamic>?) ?? {};
    return LaporanPenjualan(
      totalPendapatan: _asInt(json['total_pendapatan']),
      totalKeuntungan: _asInt(json['total_keuntungan']),
      totalTransaksi: _asInt(json['total_transaksi']),
      totalItemTerjual: _asInt(json['total_item_terjual']),
      labels: rawLabels.map((e) => e.toString()).toList(),
      values: rawValues.map((e) => _asInt(e)).toList(),
      produkTerlaris: rawProduk
          .map((e) => ProdukTerlaris.fromJson(e as Map<String, dynamic>))
          .toList(),
      periodeAwal: periode['awal']?.toString() ?? '',
      periodeAkhir: periode['akhir']?.toString() ?? '',
    );
  }
}
