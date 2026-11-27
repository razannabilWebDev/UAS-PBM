import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/api_exception.dart';
import '../../models/barang.dart';
import '../../models/pelanggan.dart';
import '../../models/transaksi.dart';
import '../../shared/async_state.dart';
import '../../shared/currency.dart';
import 'kasir_repository.dart';
import 'struk_pdf.dart';

class KasirScreen extends StatefulWidget {
  const KasirScreen({super.key, required this.repo});

  final KasirRepository repo;

  @override
  State<KasirScreen> createState() => _KasirScreenState();
}

class _CartItem {
  _CartItem({required this.barang, required this.qty});

  final Barang barang;
  int qty;

  int get subtotal => qty * barang.hargaJual;
}

class _KasirScreenState extends State<KasirScreen> {
  final _searchController = TextEditingController();
  final _bayarController = TextEditingController();
  final List<_CartItem> _cart = [];
  List<Pelanggan> _pelanggan = [];
  Pelanggan? _selectedPelanggan;
  bool _tukarPoin = false;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPelanggan();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _bayarController.dispose();
    super.dispose();
  }

  Future<void> _loadPelanggan() async {
    try {
      final list = await widget.repo.listPelanggan();
      if (!mounted) return;
      setState(() => _pelanggan = list);
    } catch (_) {
      // Pelanggan opsional — abaikan bila gagal.
    }
  }

  int get _total => _cart.fold(0, (sum, e) => sum + e.subtotal);
  int get _diskon => (_tukarPoin && _selectedPelanggan != null) ? 10000 : 0;
  int get _grandTotal => _total - _diskon < 0 ? 0 : _total - _diskon;
  int get _bayar => int.tryParse(_bayarController.text.trim()) ?? 0;
  int get _kembalian => _bayar - _grandTotal;

  Future<void> _cariBarang() async {
    final q = _searchController.text.trim();
    if (q.isEmpty) return;
    try {
      final results = await widget.repo.cariBarang(q);
      if (!mounted) return;
      if (results.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Barang tidak ditemukan.')),
        );
        return;
      }
      _addToCart(results.first);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    }
  }

  void _addToCart(Barang barang) {
    setState(() {
      final existing = _cart.where((e) => e.barang.idBarang == barang.idBarang);
      if (existing.isNotEmpty) {
        existing.first.qty++;
      } else {
        _cart.add(_CartItem(barang: barang, qty: 1));
      }
      _error = null;
    });
  }

  Future<void> _submit() async {
    if (_cart.isEmpty) {
      setState(() => _error = 'Keranjang masih kosong.');
      return;
    }
    if (_bayar < _grandTotal) {
      setState(() => _error = 'Uang bayar kurang dari grand total.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final result = await widget.repo.createTransaksi(
        items: _cart
            .map((e) => {
                  'id_barang': e.barang.idBarang,
                  'qty': e.qty,
                  'harga': e.barang.hargaJual,
                })
            .toList(),
        idPelanggan: _selectedPelanggan?.idPelanggan,
        totalHarga: _total,
        diskon: _diskon,
        bayar: _bayar,
        kembalian: _kembalian,
        tukarPoin: _tukarPoin,
      );
      final id = (result['id_transaksi'] as num?)?.toInt() ?? 0;
      if (!mounted) return;
      _cart.clear();
      _bayarController.clear();
      _tukarPoin = false;
      _selectedPelanggan = null;
      setState(() => _saving = false);
      await showDialog(
        context: context,
        builder: (context) => StrukDialog(repo: widget.repo, idTransaksi: id),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '${e.runtimeType}: $e';
        _saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kasir & Struk'),
        actions: [
          IconButton(
            tooltip: 'Riwayat transaksi',
            icon: const Icon(Icons.history),
            onPressed: () => context.push('/kasir/riwayat'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Cari barang (nama / kode)',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: _cariBarang,
                ),
              ),
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _cariBarang(),
            ),
          ),
          if (_pelanggan.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: DropdownButtonFormField<Pelanggan>(
                initialValue: _selectedPelanggan,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Pelanggan (opsional)',
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem<Pelanggan>(
                      value: null, child: Text('Tanpa pelanggan')),
                  ..._pelanggan.map(
                    (p) => DropdownMenuItem(
                      value: p,
                      child: Text('${p.namaPelanggan} (${p.poinMember} poin)'),
                    ),
                  ),
                ],
                onChanged: (v) => setState(() => _selectedPelanggan = v),
              ),
            ),
          if (_selectedPelanggan != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: CheckboxListTile(
                value: _tukarPoin,
                title: const Text('Tukar poin (diskon Rp 10.000)'),
                onChanged: (v) => setState(() => _tukarPoin = v ?? false),
              ),
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                cleanError(_error!),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          Expanded(
            child: _cart.isEmpty
                ? const AppEmpty(
                    icon: Icons.shopping_cart_outlined,
                    message: 'Keranjang kosong. Cari barang untuk mulai transaksi.',
                  )
                : ListView.builder(
                    itemCount: _cart.length,
                    itemBuilder: (context, index) {
                      final it = _cart[index];
                      return ListTile(
                        title: Text(it.barang.namaBarang),
                        subtitle: Text(
                          '${it.qty} × ${formatRupiahLengkap(it.barang.hargaJual)}',
                        ),
                        trailing: SizedBox(
                          width: 120,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline),
                                onPressed: () => setState(() {
                                  it.qty--;
                                  if (it.qty <= 0) _cart.removeAt(index);
                                }),
                              ),
                              Text('${it.qty}'),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline),
                                onPressed: () =>
                                    setState(() => it.qty++),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total'),
                    Text(formatRupiahLengkap(_total)),
                  ],
                ),
                if (_diskon > 0)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Diskon'),
                      Text('- ${formatRupiahLengkap(_diskon)}'),
                    ],
                  ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Grand Total',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    Text(formatRupiahLengkap(_grandTotal),
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _bayarController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Uang bayar',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Kembalian'),
                    Text(formatRupiahLengkap(_kembalian)),
                  ],
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: _saving ? null : _submit,
                  child: _saving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Bayar & Cetak Struk'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class StrukDialog extends StatefulWidget {
  const StrukDialog({super.key, required this.repo, required this.idTransaksi});

  final KasirRepository repo;
  final int idTransaksi;

  @override
  State<StrukDialog> createState() => _StrukDialogState();
}

class _StrukDialogState extends State<StrukDialog> {
  Transaksi? _transaksi;
  String? _error;
  bool _savingPdf = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final tr = await widget.repo.detail(widget.idTransaksi);
      if (!mounted) return;
      setState(() => _transaksi = tr);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    }
  }

  Future<void> _bagikanPdf() async {
    final tr = _transaksi;
    if (tr == null) return;
    setState(() => _savingPdf = true);
    try {
      final doc = await buildStrukPdf(tr);
      final bytes = await doc.save();
      final dir = await getTemporaryDirectory();
      final file = File(
          '${dir.path}/struk-${formatNomorTransaksi(tr.idTransaksi)}.pdf');
      await file.writeAsBytes(bytes, flush: true);
      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path)], text: 'Struk ${formatNomorTransaksi(tr.idTransaksi)}'),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal membuat PDF: $e')),
      );
    } finally {
      if (mounted) setState(() => _savingPdf = false);
    }
  }

  Future<void> _bukaPdf() async {
    final tr = _transaksi;
    if (tr == null) return;
    setState(() => _savingPdf = true);
    try {
      final doc = await buildStrukPdf(tr);
      final bytes = await doc.save();
      final dir = await getTemporaryDirectory();
      final file = File(
          '${dir.path}/struk-${formatNomorTransaksi(tr.idTransaksi)}.pdf');
      await file.writeAsBytes(bytes, flush: true);
      await OpenFilex.open(file.path);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal membuka PDF: $e')),
      );
    } finally {
      if (mounted) setState(() => _savingPdf = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Struk ${formatNomorTransaksi(widget.idTransaksi)}'),
      content: SizedBox(
        width: 340,
        child: _error != null
            ? AppError(message: cleanError(_error!), onRetry: _load)
            : _transaksi == null
                ? const AppLoading()
                : _StrukPreview(tr: _transaksi!),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Tutup'),
        ),
        TextButton(
          onPressed: _savingPdf ? null : _bukaPdf,
          child: const Text('Buka PDF'),
        ),
        FilledButton(
          onPressed: _savingPdf ? null : _bagikanPdf,
          child: _savingPdf
              ? const SizedBox(
                  height: 16,
                  width: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Bagikan'),
        ),
      ],
    );
  }
}

class _StrukPreview extends StatelessWidget {
  const _StrukPreview({required this.tr});

  final Transaksi tr;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(12),
      child: DefaultTextStyle(
        style: const TextStyle(
            fontFamily: 'monospace', fontSize: 12, color: Colors.black),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Groceria',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const Text('Jl. Kebun Kelapa Sawit No. 123\nTelp: 0812-3456-7890',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10)),
            const Divider(),
            Text('No. : ${formatNomorTransaksi(tr.idTransaksi)}'),
            Text('Tgl.: ${formatTanggalStruk(tr.tanggal)}'),
            Text('Kasir: ${tr.namaKasir}'),
            const Divider(),
            ...tr.items.map(
              (it) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(it.namaBarang),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${it.jumlah} x ${formatRupiah(it.hargaJual)}'),
                      Text(formatRupiah(it.subtotal)),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [const Text('Total Belanja'), Text(formatRupiah(tr.totalHarga))],
            ),
            if (tr.diskon > 0)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Diskon'),
                  Text('- ${formatRupiah(tr.diskon)}'),
                ],
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('GRAND TOTAL',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                Text(formatRupiah(tr.grandTotal),
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [const Text('Tunai'), Text(formatRupiah(tr.bayar))],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Kembalian'),
                Text(formatRupiah(tr.kembalian))
              ],
            ),
            if (tr.namaPelanggan != null && tr.namaPelanggan!.isNotEmpty) ...[
              const Divider(),
              Text('MEMBER: ${tr.namaPelanggan!.toUpperCase()}',
                  textAlign: TextAlign.center),
              Text('Poin didapat: +${tr.poinDidapat} Poin',
                  textAlign: TextAlign.center),
            ],
            const Divider(),
            const Text('Terima Kasih Atas Kunjungan Anda',
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
