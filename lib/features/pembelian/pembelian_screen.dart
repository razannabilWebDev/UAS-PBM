import 'package:flutter/material.dart';

import '../../core/api_exception.dart';
import '../../models/barang.dart';
import '../../models/pembelian.dart';
import '../../models/supplier.dart';
import '../../shared/async_state.dart';
import '../../shared/currency.dart';
import 'pembelian_repository.dart';

class PembelianScreen extends StatefulWidget {
  const PembelianScreen({super.key, required this.repo});

  final PembelianRepository repo;

  @override
  State<PembelianScreen> createState() => _PembelianScreenState();
}

class _PembelianScreenState extends State<PembelianScreen> {
  List<Pembelian> _list = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await widget.repo.list();
      if (!mounted) return;
      setState(() => _list = items);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openForm() async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => _PembelianFormDialog(repo: widget.repo),
    );
    if (saved == true) _load();
  }

  Future<void> _openDetail(int id) async {
    showDialog(
      context: context,
      builder: (context) => _PembelianDetailDialog(repo: widget.repo, id: id),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pembelian Supplier')),
      floatingActionButton: FloatingActionButton(
        onPressed: _openForm,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const AppLoading()
                : _error != null
                    ? AppError(message: cleanError(_error!), onRetry: _load)
                    : _list.isEmpty
                    ? const AppEmpty(message: 'Belum ada pembelian.')
                    : RefreshIndicator(
                        onRefresh: _load,
                        child: ListView.builder(
                          itemCount: _list.length,
                          itemBuilder: (context, index) {
                            final p = _list[index];
                            return ListTile(
                              leading: const Icon(Icons.local_shipping_outlined),
                              title: Text('Pembelian #${p.idPembelian}'),
                              subtitle: Text(
                                '${p.namaSupplier} • ${formatTanggalStruk(p.tanggal)}',
                              ),
                              trailing: Text(
                                formatRupiahLengkap(p.totalPembelian),
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              onTap: () => _openDetail(p.idPembelian),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _PembelianFormDialog extends StatefulWidget {
  const _PembelianFormDialog({required this.repo});

  final PembelianRepository repo;

  @override
  State<_PembelianFormDialog> createState() => _PembelianFormDialogState();
}

class _CartItem {
  _CartItem({required this.barang, required this.qty, required this.harga});

  final Barang barang;
  int qty;
  int harga;

  int get subtotal => qty * harga;
}

class _PembelianFormDialogState extends State<_PembelianFormDialog> {
  List<Supplier> _suppliers = [];
  List<Barang> _barangs = [];
  Supplier? _selectedSupplier;
  final List<_CartItem> _cart = [];
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait([
        widget.repo.listSupplier(),
        widget.repo.listBarang(),
      ]);
      if (!mounted) return;
      setState(() {
        _suppliers = results[0] as List<Supplier>;
        _barangs = results[1] as List<Barang>;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  int get _total => _cart.fold(0, (sum, item) => sum + item.subtotal);

  Future<void> _addItem() async {
    final barang = await showDialog<Barang>(
      context: context,
      builder: (context) => _PilihBarangDialog(barangs: _barangs),
    );
    if (barang == null || !mounted) return;
    final qtyController = TextEditingController(text: '1');
    final hargaController = TextEditingController(
      text: barang.hargaBeli > 0 ? barang.hargaBeli.toString() : '0',
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(barang.namaBarang),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: qtyController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Jumlah'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: hargaController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Harga beli per satuan'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final qty = int.tryParse(qtyController.text) ?? 0;
              final harga = int.tryParse(hargaController.text) ?? 0;
              if (qty > 0 && harga > 0) Navigator.pop(context, true);
            },
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    setState(() {
      _cart.add(_CartItem(
        barang: barang,
        qty: int.parse(qtyController.text),
        harga: int.parse(hargaController.text),
      ));
    });
  }

  Future<void> _submit() async {
    if (_selectedSupplier == null) {
      setState(() => _error = 'Pilih supplier terlebih dahulu.');
      return;
    }
    if (_cart.isEmpty) {
      setState(() => _error = 'Tambahkan minimal satu barang.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.repo.create(
        idSupplier: _selectedSupplier!.idSupplier,
        items: _cart
            .map((e) => {
                  'id_barang': e.barang.idBarang,
                  'qty': e.qty,
                  'harga_beli': e.harga,
                })
            .toList(),
      );
      if (!mounted) return;
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pembelian berhasil disimpan.')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = '${e.runtimeType}: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Pembelian Baru'),
      content: SizedBox(
        width: 480,
        child: _loading
            ? const AppLoading(message: 'Memuat supplier & barang...')
            : SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<Supplier>(
                      initialValue: _selectedSupplier,
                      decoration: const InputDecoration(
                        labelText: 'Supplier',
                        border: OutlineInputBorder(),
                      ),
                      items: _suppliers
                          .map((s) => DropdownMenuItem(
                                value: s,
                                child: Text(s.namaSupplier),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedSupplier = v),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Barang dibeli',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        TextButton.icon(
                          onPressed: _addItem,
                          icon: const Icon(Icons.add),
                          label: const Text('Tambah'),
                        ),
                      ],
                    ),
                    if (_cart.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text('Belum ada barang.'),
                      )
                    else
                      ..._cart.asMap().entries.map((entry) {
                        final i = entry.key;
                        final item = entry.value;
                        return ListTile(
                          title: Text(item.barang.namaBarang),
                          subtitle: Text(
                            '${item.qty} × ${formatRupiahLengkap(item.harga)}',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(formatRupiahLengkap(item.subtotal)),
                              IconButton(
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () =>
                                    setState(() => _cart.removeAt(i)),
                              ),
                            ],
                          ),
                        );
                      }),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        Text(
                          formatRupiahLengkap(_total),
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                      ],
                    ),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: AppError(
                          message: cleanError(_error!),
                          onRetry: () => setState(() => _error = null),
                        ),
                      ),
                  ],
                ),
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: _saving
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Simpan'),
        ),
      ],
    );
  }
}

class _PilihBarangDialog extends StatelessWidget {
  const _PilihBarangDialog({required this.barangs});

  final List<Barang> barangs;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Pilih Barang'),
      content: SizedBox(
        width: 400,
        child: barangs.isEmpty
            ? const Text('Tidak ada barang.')
            : ListView.builder(
                shrinkWrap: true,
                itemCount: barangs.length,
                itemBuilder: (context, index) {
                  final b = barangs[index];
                  return ListTile(
                    title: Text(b.namaBarang),
                    subtitle: Text('Beli: ${formatRupiahLengkap(b.hargaBeli)}'),
                    onTap: () => Navigator.pop(context, b),
                  );
                },
              ),
      ),
    );
  }
}

class _PembelianDetailDialog extends StatefulWidget {
  const _PembelianDetailDialog({required this.repo, required this.id});

  final PembelianRepository repo;
  final int id;

  @override
  State<_PembelianDetailDialog> createState() => _PembelianDetailDialogState();
}

class _PembelianDetailDialogState extends State<_PembelianDetailDialog> {
  Pembelian? _detail;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final detail = await widget.repo.detail(widget.id);
      if (!mounted) return;
      setState(() => _detail = detail);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Detail Pembelian #${widget.id}'),
      content: SizedBox(
        width: 420,
        child: _error != null
            ? AppError(message: cleanError(_error!), onRetry: _load)
            : _detail == null
                ? const AppLoading()
                : SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Supplier: ${_detail!.namaSupplier}'),
                        Text('Tanggal: ${formatTanggalStruk(_detail!.tanggal)}'),
                        const Divider(),
                        ..._detail!.items.map(
                          (it) => ListTile(
                            title: Text(it.namaBarang),
                            subtitle: Text(
                              '${it.jumlah} × ${formatRupiahLengkap(it.hargaBeli)}',
                            ),
                            trailing: Text(formatRupiahLengkap(it.subtotal)),
                          ),
                        ),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            Text(
                              formatRupiahLengkap(_detail!.totalPembelian),
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 18),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Tutup'),
        ),
      ],
    );
  }
}
