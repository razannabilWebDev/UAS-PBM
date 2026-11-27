/// `transaksi.php` mengembalikan head sebagai string (mysqli fetch_assoc tanpa
/// cast) tetapi item sudah di-cast int. Parser ini menerima keduanya.
int _asInt(dynamic value) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

class TransaksiItem {
  const TransaksiItem({
    required this.idBarang,
    required this.namaBarang,
    required this.jumlah,
    required this.hargaJual,
    required this.subtotal,
  });

  final int idBarang;
  final String namaBarang;
  final int jumlah;
  final int hargaJual;
  final int subtotal;

  factory TransaksiItem.fromJson(Map<String, dynamic> json) {
    return TransaksiItem(
      idBarang: _asInt(json['id_barang']),
      namaBarang: json['nama_barang']?.toString() ?? '',
      jumlah: _asInt(json['jumlah']),
      hargaJual: _asInt(json['harga_jual']),
      subtotal: _asInt(json['subtotal']),
    );
  }
}

/// Baris riwayat dari `GET /api/transaksi.php` (tanpa `items`).
class TransaksiRingkas {
  const TransaksiRingkas({
    required this.idTransaksi,
    required this.tanggal,
    required this.totalHarga,
    required this.diskon,
    required this.bayar,
    required this.kembalian,
    required this.poinDidapat,
    required this.idPelanggan,
    required this.namaPelanggan,
    required this.namaKasir,
    required this.jumlahItem,
  });

  final int idTransaksi;
  final String tanggal;
  final int totalHarga;
  final int diskon;
  final int bayar;
  final int kembalian;
  final int poinDidapat;
  final int idPelanggan;
  final String? namaPelanggan;
  final String namaKasir;
  final int jumlahItem;

  factory TransaksiRingkas.fromJson(Map<String, dynamic> json) {
    return TransaksiRingkas(
      idTransaksi: _asInt(json['id_transaksi']),
      tanggal: json['tanggal']?.toString() ?? '',
      totalHarga: _asInt(json['total_harga']),
      diskon: _asInt(json['diskon']),
      bayar: _asInt(json['bayar']),
      kembalian: _asInt(json['kembalian']),
      poinDidapat: _asInt(json['poin_didapat']),
      idPelanggan: _asInt(json['id_pelanggan']),
      namaPelanggan: json['nama_pelanggan']?.toString(),
      namaKasir: json['nama_kasir']?.toString() ?? '',
      jumlahItem: _asInt(json['jumlah_item']),
    );
  }
}

class Transaksi {
  const Transaksi({
    required this.idTransaksi,
    required this.tanggal,
    required this.totalHarga,
    required this.diskon,
    required this.bayar,
    required this.kembalian,
    required this.poinDidapat,
    required this.idPelanggan,
    required this.namaKasir,
    required this.namaPelanggan,
    required this.items,
  });

  final int idTransaksi;
  final String tanggal;
  final int totalHarga;
  final int diskon;
  final int bayar;
  final int kembalian;
  final int poinDidapat;
  final int idPelanggan;
  final String namaKasir;
  final String? namaPelanggan;
  final List<TransaksiItem> items;

  int get grandTotal => totalHarga - diskon;

  factory Transaksi.fromDetailJson(Map<String, dynamic> json) {
    final head = (json['transaksi'] as Map<String, dynamic>?) ?? {};
    final rawItems = (json['items'] as List<dynamic>?) ?? [];
    return Transaksi(
      idTransaksi: _asInt(head['id_transaksi']),
      tanggal: head['tanggal']?.toString() ?? '',
      totalHarga: _asInt(head['total_harga']),
      diskon: _asInt(head['diskon']),
      bayar: _asInt(head['bayar']),
      kembalian: _asInt(head['kembalian']),
      poinDidapat: _asInt(head['poin_didapat']),
      idPelanggan: _asInt(head['id_pelanggan']),
      namaKasir: head['nama_kasir']?.toString() ?? '',
      namaPelanggan: head['nama_pelanggan']?.toString(),
      items: rawItems
          .map((e) => TransaksiItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
