class Barang {
  const Barang({
    required this.idBarang,
    required this.namaBarang,
    required this.kategori,
    required this.hargaBeli,
    required this.hargaJual,
    required this.satuan,
    required this.jumlahStok,
    required this.stokMinimum,
    required this.statusBarang,
  });

  final int idBarang;
  final String namaBarang;
  final String kategori;
  final int hargaBeli;
  final int hargaJual;
  final String satuan;
  final int jumlahStok;
  final int stokMinimum;
  final String statusBarang;

  factory Barang.fromJson(Map<String, dynamic> json) {
    return Barang(
      idBarang: (json['id_barang'] as num?)?.toInt() ?? 0,
      namaBarang: json['nama_barang']?.toString() ?? '',
      kategori: json['kategori']?.toString() ?? '',
      hargaBeli: (json['harga_beli'] as num?)?.toInt() ?? 0,
      hargaJual: (json['harga_jual'] as num?)?.toInt() ?? 0,
      satuan: json['satuan']?.toString() ?? 'pcs',
      jumlahStok: (json['jumlah_stok'] as num?)?.toInt() ?? 0,
      stokMinimum: (json['stok_minimum'] as num?)?.toInt() ?? 0,
      statusBarang: json['status_barang']?.toString() ?? 'aktif',
    );
  }
}
