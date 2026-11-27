class Supplier {
  const Supplier({required this.idSupplier, required this.namaSupplier});

  final int idSupplier;
  final String namaSupplier;

  factory Supplier.fromJson(Map<String, dynamic> json) {
    return Supplier(
      idSupplier: (json['id_supplier'] as num?)?.toInt() ?? 0,
      namaSupplier: json['nama_supplier']?.toString() ?? '',
    );
  }
}
