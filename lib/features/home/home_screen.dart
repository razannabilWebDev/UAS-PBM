import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_config.dart';
import '../../models/user.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.user, required this.onLogout});

  final AppUser user;
  final Future<void> Function() onLogout;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Groceria'),
        actions: [
          IconButton(
            tooltip: 'Pengaturan',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Halo, ${user.username}',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text('Role: ${user.role} • ${user.email}'),
                    const SizedBox(height: 4),
                    Text('Server: ${AppConfig.baseUrl}',
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (user.isAdmin) ...[
              ListTile(
                leading: const Icon(Icons.insights),
                title: const Text('Laporan Penjualan'),
                subtitle: const Text('Ringkasan & grafik per periode (admin)'),
                onTap: () => context.push('/admin/laporan'),
              ),
              ListTile(
                leading: const Icon(Icons.people_outline),
                title: const Text('Kelola Pengguna'),
                subtitle: const Text('Tambah/edit/hapus user & role (admin)'),
                onTap: () => context.push('/admin/user'),
              ),
              ListTile(
                leading: const Icon(Icons.inventory_2_outlined),
                title: const Text('Data Barang'),
                subtitle: const Text('CRUD barang & stok (admin)'),
                onTap: () => context.push('/admin/barang'),
              ),
              ListTile(
                leading: const Icon(Icons.shopping_cart_outlined),
                title: const Text('Pembelian Supplier'),
                subtitle: const Text('Restock + harga otomatis (admin)'),
                onTap: () => context.push('/admin/pembelian'),
              ),
            ],
            if (user.isKasir) ...[
              ListTile(
                leading: const Icon(Icons.point_of_sale_outlined),
                title: const Text('Kasir & Struk'),
                subtitle: const Text('Transaksi penjualan + struk PDF'),
                onTap: () => context.push('/kasir/transaksi'),
              ),
            ],
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Keluar'),
              onTap: () async {
                await onLogout();
                if (context.mounted) context.go('/login');
              },
            ),
          ],
        ),
      ),
    );
  }
}
