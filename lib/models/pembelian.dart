/// API `pembelian.php` mengembalikan field detail sebagai string (mysqli
/// fetch_all tanpa cast), jadi parser ini menerima num ATAU string.
int _asInt(dynamic value) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

class PembelianItem {
  const PembelianItem({
    required this.idBarang,
    required this.namaBarang,
    required this.jumlah,
    required this.hargaBeli,
    required this.subtotal,
  });

  final int idBarang;
  final String namaBarang;
  final int jumlah;
  final int hargaBeli;
  final int subtotal;

  factory PembelianItem.fromJson(Map<String, dynamic> json) {
    return PembelianItem(
      idBarang: _asInt(json['id_barang']),
      namaBarang: json['nama_barang']?.toString() ?? '',
      jumlah: _asInt(json['jumlah']),
      hargaBeli: _asInt(json['harga_beli']),
      subtotal: _asInt(json['subtotal']),
    );
  }
}

/// Pembelian supplier (restock) dari `GET /api/pembelian.php?id=`.
class Pembelian {
  const Pembelian({
    required this.idPembelian,
    required this.tanggal,
    required this.idSupplier,
    required this.namaSupplier,
    required this.totalPembelian,
    required this.items,
  });

  final int idPembelian;
  final String tanggal;
  final int idSupplier;
  final String namaSupplier;
  final int totalPembelian;
  final List<PembelianItem> items;

  /// Untuk GET list (tanpa `items`).
  factory Pembelian.fromJson(Map<String, dynamic> json) {
    return Pembelian(
      idPembelian: _asInt(json['id_pembelian']),
      tanggal: json['tanggal']?.toString() ?? '',
      idSupplier: _asInt(json['id_supplier']),
      namaSupplier: json['nama_supplier']?.toString() ?? '',
      totalPembelian: _asInt(json['total_pembelian']),
      items: const [],
    );
  }

  factory Pembelian.fromDetailJson(Map<String, dynamic> json) {
    final head = (json['pembelian'] as Map<String, dynamic>?) ?? {};
    final rawItems = (json['items'] as List<dynamic>?) ?? [];
    return Pembelian(
      idPembelian: _asInt(head['id_pembelian']),
      tanggal: head['tanggal']?.toString() ?? '',
      idSupplier: _asInt(head['id_supplier']),
      namaSupplier: head['nama_supplier']?.toString() ?? '',
      totalPembelian: _asInt(head['total_pembelian']),
      items: rawItems
          .map((e) => PembelianItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
