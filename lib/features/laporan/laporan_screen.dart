import 'package:flutter/material.dart';

import '../../core/api_exception.dart';
import '../../models/laporan.dart';
import '../../shared/async_state.dart';
import '../../shared/currency.dart';
import 'laporan_repository.dart';

class LaporanScreen extends StatefulWidget {
  const LaporanScreen({super.key, required this.repo});

  final LaporanRepository repo;

  @override
  State<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends State<LaporanScreen> {
  final _awalController = TextEditingController();
  final _akhirController = TextEditingController();
  LaporanPenjualan? _laporan;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _awalController.dispose();
    _akhirController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await widget.repo.fetch(
        awal: _awalController.text.trim(),
        akhir: _akhirController.text.trim(),
      );
      if (!mounted) return;
      setState(() => _laporan = result);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pickTanggal(TextEditingController controller) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 1),
    );
    if (picked != null) {
      controller.text =
          '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = _laporan;
    return Scaffold(
      appBar: AppBar(title: const Text('Laporan Penjualan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _awalController,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'Dari tanggal',
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.calendar_today),
                    ),
                    onTap: () => _pickTanggal(_awalController),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _akhirController,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'Sampai tanggal',
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.calendar_today),
                    ),
                    onTap: () => _pickTanggal(_akhirController),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text('Kosongkan kedua tanggal untuk menampilkan semua data.',
                style: TextStyle(fontSize: 12)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: _loading ? null : _load,
                    child: const Text('Tampilkan'),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: _loading
                      ? null
                      : () {
                          _awalController.clear();
                          _akhirController.clear();
                          _load();
                        },
                  child: const Text('Reset'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_loading)
              const AppLoading(message: 'Memuat laporan...')
            else if (_error != null)
              AppError(message: cleanError(_error!), onRetry: _load)
            else if (l == null)
              const AppEmpty(message: 'Belum ada data laporan.')
            else ...[
              LayoutBuilder(
                builder: (context, constraints) {
                  final cardWidth = constraints.maxWidth >= 400
                      ? (constraints.maxWidth - 8) / 2
                      : constraints.maxWidth;
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _ringkasan('Total Pendapatan',
                          formatRupiahLengkap(l.totalPendapatan),
                          Icons.attach_money, cardWidth),
                      _ringkasan('Keuntungan',
                          formatRupiahLengkap(l.totalKeuntungan),
                          Icons.trending_up, cardWidth),
                      _ringkasan('Transaksi', '${l.totalTransaksi}',
                          Icons.receipt, cardWidth),
                      _ringkasan('Item Terjual', '${l.totalItemTerjual}',
                          Icons.inventory_2_outlined, cardWidth),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),
              Text('Penjualan Harian',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              if (l.values.isEmpty)
                const Text('Tidak ada data pada periode ini.')
              else
                SizedBox(
                  height: 160,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(l.values.length, (i) {
                      final max = l.values.isEmpty
                          ? 0
                          : l.values.reduce((a, b) => a > b ? a : b);
                      final raw = max <= 0
                          ? 0.0
                          : (l.values[i] / max).clamp(0.0, 1.0).toDouble();
                      final height = raw.isNaN ? 0.0 : raw;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                height: height * 100,
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.primary,
                                  borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(4)),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(i < l.labels.length ? l.labels[i] : '',
                                  style: const TextStyle(fontSize: 9),
                                  textAlign: TextAlign.center),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              const SizedBox(height: 20),
              Text('Produk Terlaris',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              if (l.produkTerlaris.isEmpty)
                const Text('Tidak ada data.')
              else
                ...l.produkTerlaris.map(
                  (p) => ListTile(
                    dense: true,
                    title: Text(p.namaBarang),
                    subtitle: Text('${p.totalTerjual} terjual'),
                    trailing: Text(formatRupiahLengkap(p.totalPendapatan)),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _ringkasan(
    String label,
    String value,
    IconData icon,
    double cardWidth,
  ) {
    return SizedBox(
      width: cardWidth,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(icon, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: const TextStyle(fontSize: 11)),
                    Text(value,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
