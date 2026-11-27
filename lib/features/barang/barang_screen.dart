import 'package:flutter/material.dart';

import '../../core/api_exception.dart';
import '../../models/barang.dart';
import '../../models/user.dart';
import '../../shared/async_state.dart';
import '../../shared/currency.dart';
import '../../shared/validators.dart';
import 'barang_repository.dart';

class BarangScreen extends StatefulWidget {
  const BarangScreen({super.key, required this.repo, required this.user});

  final BarangRepository repo;
  final AppUser user;

  @override
  State<BarangScreen> createState() => _BarangScreenState();
}

class _BarangScreenState extends State<BarangScreen> {
  final _searchController = TextEditingController();
  List<Barang> _items = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await widget.repo.list(query: _searchController.text);
      if (!mounted) return;
      setState(() => _items = items);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openForm({Barang? barang}) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => _BarangFormDialog(repo: widget.repo, barang: barang),
    );
    if (saved == true) _load();
  }

  Future<void> _delete(Barang barang) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus barang?'),
        content: Text('"${barang.namaBarang}" akan dihapus beserta datanya.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await widget.repo.delete(barang.idBarang);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Barang dihapus.')),
      );
      _load();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Data Barang')),
      floatingActionButton: widget.user.isAdmin
          ? FloatingActionButton(
              onPressed: () => _openForm(),
              child: const Icon(Icons.add),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Cari barang / kategori',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _load(),
            ),
          ),
          Expanded(
            child: _loading
                ? const AppLoading()
                : _error != null
                    ? AppError(message: cleanError(_error!), onRetry: _load)
                    : _items.isEmpty
                    ? const AppEmpty(message: 'Belum ada barang.')
                    : RefreshIndicator(
                        onRefresh: _load,
                        child: ListView.builder(
                          itemCount: _items.length,
                          itemBuilder: (context, index) {
                            final item = _items[index];
                            return ListTile(
                              title: Text(item.namaBarang),
                              subtitle: Text(
                                '${item.kategori} • Stok ${item.jumlahStok} ${item.satuan} • '
                                '${formatRupiahLengkap(item.hargaJual)}',
                              ),
                              trailing: widget.user.isAdmin
                                  ? Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.edit_outlined),
                                          onPressed: () =>
                                              _openForm(barang: item),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete_outline),
                                          onPressed: () => _delete(item),
                                        ),
                                      ],
                                    )
                                  : null,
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

class _BarangFormDialog extends StatefulWidget {
  const _BarangFormDialog({required this.repo, this.barang});

  final BarangRepository repo;
  final Barang? barang;

  @override
  State<_BarangFormDialog> createState() => _BarangFormDialogState();
}

class _BarangFormDialogState extends State<_BarangFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nama;
  late final TextEditingController _kategori;
  late final TextEditingController _hargaBeli;
  late final TextEditingController _hargaJual;
  late final TextEditingController _satuan;
  late final TextEditingController _stok;
  late final TextEditingController _stokMin;
  String _status = 'aktif';
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final b = widget.barang;
    _nama = TextEditingController(text: b?.namaBarang ?? '');
    _kategori = TextEditingController(text: b?.kategori ?? '');
    _hargaBeli = TextEditingController(text: b?.hargaBeli.toString() ?? '0');
    _hargaJual = TextEditingController(text: b?.hargaJual.toString() ?? '0');
    _satuan = TextEditingController(text: b?.satuan ?? 'pcs');
    _stok = TextEditingController(text: b?.jumlahStok.toString() ?? '0');
    _stokMin = TextEditingController(text: b?.stokMinimum.toString() ?? '0');
    _status = b?.statusBarang ?? 'aktif';
  }

  @override
  void dispose() {
    _nama.dispose();
    _kategori.dispose();
    _hargaBeli.dispose();
    _hargaJual.dispose();
    _satuan.dispose();
    _stok.dispose();
    _stokMin.dispose();
    super.dispose();
  }

  int _intOf(TextEditingController c) => int.tryParse(c.text.trim()) ?? 0;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final body = <String, dynamic>{
      'nama_barang': _nama.text.trim(),
      'kategori': _kategori.text.trim(),
      'harga_beli': _intOf(_hargaBeli),
      'harga_jual': _intOf(_hargaJual),
      'satuan': _satuan.text.trim().isEmpty ? 'pcs' : _satuan.text.trim(),
      'status_barang': _status,
      'jumlah_stok': _intOf(_stok),
      'stok_minimum': _intOf(_stokMin),
    };
    final b = widget.barang;
    if (b != null) body['id_barang'] = b.idBarang;

    try {
      if (b == null) {
        await widget.repo.create(body);
      } else {
        await widget.repo.update(body);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      // Tangkap SEMUA error (bukan hanya ApiException) supaya UI tidak
      // terjebak loading tanpa pesan saat request gagal / timeout.
      if (!mounted) return;
      setState(() => _error = '${e.runtimeType}: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.barang == null ? 'Tambah Barang' : 'Edit Barang'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _field(_nama, 'Nama barang', required: true),
                _field(_kategori, 'Kategori'),
                _field(_hargaBeli, 'Harga beli', numeric: true),
                _field(_hargaJual, 'Harga jual', numeric: true, required: true),
                _field(_satuan, 'Satuan (pcs, kg, ...)'),
                _field(_stok, 'Jumlah stok', numeric: true),
                _field(_stokMin, 'Stok minimum', numeric: true),
                DropdownButtonFormField<String>(
                  initialValue: _status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: const [
                    DropdownMenuItem(value: 'aktif', child: Text('Aktif')),
                    DropdownMenuItem(value: 'nonaktif', child: Text('Nonaktif')),
                  ],
                  onChanged: (v) => setState(() => _status = v ?? 'aktif'),
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(_error!,
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.error)),
                  ),
              ],
            ),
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

  Widget _field(
    TextEditingController controller,
    String label, {
    bool numeric = false,
    bool required = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: numeric ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(labelText: label),
        validator: (value) {
          if (required) return Validators.required(value, label: label);
          if (numeric) {
            return label.toLowerCase().contains('stok')
                ? Validators.nonNegativeInt(value, label: label)
                : Validators.positiveInt(value, label: label);
          }
          return null;
        },
      ),
    );
  }
}
