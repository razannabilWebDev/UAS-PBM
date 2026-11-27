import 'package:flutter/material.dart';

import '../../core/api_exception.dart';
import '../../shared/async_state.dart';
import '../../shared/currency.dart';
import 'kasir_repository.dart';
import 'kasir_screen.dart';

class RiwayatTransaksiScreen extends StatefulWidget {
  const RiwayatTransaksiScreen({super.key, required this.repo});

  final KasirRepository repo;

  @override
  State<RiwayatTransaksiScreen> createState() => _RiwayatTransaksiScreenState();
}

class _RiwayatTransaksiScreenState extends State<RiwayatTransaksiScreen> {
  List<TransaksiRingkas> _list = [];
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
      final list = await widget.repo.listTransaksi();
      if (!mounted) return;
      setState(() => _list = list);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openStruk(int id) async {
    showDialog(
      context: context,
      builder: (context) => StrukDialog(repo: widget.repo, idTransaksi: id),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Transaksi')),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const AppLoading()
                : _error != null
                    ? AppError(message: cleanError(_error!), onRetry: _load)
                    : _list.isEmpty
                    ? const AppEmpty(message: 'Belum ada transaksi.')
                    : RefreshIndicator(
                        onRefresh: _load,
                        child: ListView.builder(
                          itemCount: _list.length,
                          itemBuilder: (context, index) {
                            final t = _list[index];
                            return ListTile(
                              leading: const Icon(Icons.receipt_long_outlined),
                              title: Text('TRC ${formatNomorTransaksi(t.idTransaksi)}'),
                              subtitle: Text(
                                '${formatTanggalStruk(t.tanggal)} • ${t.namaKasir} • '
                                '${t.jumlahItem} item',
                              ),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    formatRupiahLengkap(t.totalHarga - t.diskon),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                  Text('Bayar ${formatRupiah(t.bayar)}',
                                      style: const TextStyle(fontSize: 11)),
                                ],
                              ),
                              onTap: () => _openStruk(t.idTransaksi),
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
