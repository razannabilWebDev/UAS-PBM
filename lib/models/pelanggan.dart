class Pelanggan {
  const Pelanggan({
    required this.idPelanggan,
    required this.namaPelanggan,
    this.noHp,
    this.poinMember = 0,
  });

  final int idPelanggan;
  final String namaPelanggan;
  final String? noHp;
  final int poinMember;

  factory Pelanggan.fromJson(Map<String, dynamic> json) {
    return Pelanggan(
      idPelanggan: (json['id_pelanggan'] as num?)?.toInt() ?? 0,
      namaPelanggan: json['nama_pelanggan']?.toString() ?? '',
      noHp: json['no_hp']?.toString(),
      poinMember: (json['poin_member'] as num?)?.toInt() ?? 0,
    );
  }
}
