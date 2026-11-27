import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../models/transaksi.dart';
import '../../shared/currency.dart';

/// Struk thermal 80mm meniru `transaksi/cetak_struk.php`.
/// Memakai Courier (Type1 bawaan package:pdf) agar monospace seperti web.
Future<pw.Document> buildStrukPdf(Transaksi tr) async {
  final doc = pw.Document();
  final mono = pw.Font.courier();
  final monoBold = pw.Font.courierBold();

  // 80mm ≈ 227 PDF points. Margin 5mm agar tidak terpotong printer thermal.
  const pageFormat = PdfPageFormat(80 * PdfPageFormat.mm, 297 * PdfPageFormat.mm,
      marginAll: 5 * PdfPageFormat.mm);

  pw.TextStyle style(double size, {bool bold = false}) => pw.TextStyle(
        font: bold ? monoBold : mono,
        fontSize: size,
      );

  final dashed = pw.Divider(
    color: PdfColors.black,
    thickness: 0.5,
    height: 8,
  );

  pw.Widget row(String label, String value, {bool bold = false}) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 1),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(label, style: style(9, bold: bold)),
            pw.Text(value, style: style(9, bold: bold)),
          ],
        ),
      );

  doc.addPage(
    pw.Page(
      pageFormat: pageFormat,
      margin: const pw.EdgeInsets.all(4),
      build: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Text('Groceria',
              textAlign: pw.TextAlign.center, style: style(16, bold: true)),
          pw.SizedBox(height: 4),
          pw.Text('Jl. Kebun Kelapa Sawit No. 123\nTelp: 0812-3456-7890',
              textAlign: pw.TextAlign.center, style: style(8)),
          dashed,
          row('No.', formatNomorTransaksi(tr.idTransaksi)),
          row('Tgl.', formatTanggalStruk(tr.tanggal)),
          row('Kasir', tr.namaKasir),
          dashed,
          ...tr.items.expand(
            (it) => [
              pw.Text(it.namaBarang, style: style(9)),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('${it.jumlah} x ${formatRupiah(it.hargaJual)}',
                      style: style(9)),
                  pw.Text(formatRupiah(it.subtotal), style: style(9, bold: true)),
                ],
              ),
            ],
          ),
          dashed,
          row('Total Belanja', formatRupiahLengkap(tr.totalHarga)),
          if (tr.diskon > 0)
            row('Diskon (Tukar Poin)', '- ${formatRupiahLengkap(tr.diskon)}'),
          row('GRAND TOTAL', formatRupiahLengkap(tr.grandTotal), bold: true),
          row('Tunai', formatRupiahLengkap(tr.bayar)),
          row('Kembalian', formatRupiahLengkap(tr.kembalian)),
          dashed,
          if (tr.namaPelanggan != null && tr.namaPelanggan!.isNotEmpty) ...[
            pw.Text('MEMBER: ${tr.namaPelanggan!.toUpperCase()}',
                textAlign: pw.TextAlign.center, style: style(9, bold: true)),
            pw.Text('Poin didapat: +${tr.poinDidapat} Poin',
                textAlign: pw.TextAlign.center, style: style(8)),
            dashed,
          ],
          pw.SizedBox(height: 8),
          pw.Text('Terima Kasih Atas Kunjungan Anda',
              textAlign: pw.TextAlign.center, style: style(9, bold: true)),
          pw.Text('Barang yang sudah dibeli tidak dapat ditukar/dikembalikan',
              textAlign: pw.TextAlign.center, style: style(7)),
        ],
      ),
    ),
  );

  return doc;
}
