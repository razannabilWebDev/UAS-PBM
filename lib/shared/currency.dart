import 'package:intl/intl.dart';

/// Samakan dengan `number_format($angka, 0, ',', '.')` di PHP.
/// Contoh: 12345 -> "12.345"
String formatRupiah(num amount) {
  final rounded = amount.round();
  final sign = rounded < 0 ? '-' : '';
  return '$sign${NumberFormat.decimalPattern('id_ID').format(rounded.abs())}';
}

String formatRupiahLengkap(num amount) => 'Rp ${formatRupiah(amount)}';

/// `tanggal` dari API berformat `YYYY-MM-DD HH:MM:SS`.
String formatTanggalStruk(String tanggal) {
  final parsed = DateTime.tryParse(tanggal.replaceFirst(' ', 'T'));
  if (parsed == null) return tanggal;
  return DateFormat('dd/MM/yyyy HH:mm').format(parsed);
}

String formatNomorTransaksi(int id) => 'TRC-${id.toString().padLeft(5, '0')}';
