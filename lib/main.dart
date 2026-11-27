import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/api_client.dart';
import 'core/app_config.dart';
import 'core/router.dart';
import 'core/token_storage.dart';
import 'features/auth/auth_repository.dart';
import 'features/auth/password_reset_repository.dart';
import 'features/barang/barang_repository.dart';
import 'features/laporan/laporan_repository.dart';
import 'features/kasir/kasir_repository.dart';
import 'features/pembelian/pembelian_repository.dart';
import 'features/user/user_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await AppConfig.init();

  final tokenStorage = TokenStorage();
  final apiClient = ApiClient(tokenStorage);

  late final AppRouter appRouter;
  final authRepository = AuthRepository(
    apiClient,
    tokenStorage,
    (user) => appRouter.setCurrentUser(user),
  );
  final barangRepository = BarangRepository(apiClient);
  final pembelianRepository = PembelianRepository(apiClient);
  final kasirRepository = KasirRepository(apiClient);
  final userRepository = UserRepository(apiClient);
  final passwordResetRepository = PasswordResetRepository(apiClient);
  final laporanRepository = LaporanRepository(apiClient);
  appRouter = AppRouter(
    tokenStorage,
    authRepository,
    barangRepository,
    apiClient,
    pembelianRepository,
    kasirRepository,
    userRepository,
    passwordResetRepository,
    laporanRepository,
  );

  // Token kedaluwarsa / ditendang karena login di perangkat lain.
  apiClient.onUnauthorized = () {
    appRouter.setCurrentUser(null);
    appRouter.router.go('/login');
  };

  // Jika sesi tersimpan, validasi ke server sebelum router menentukan arah.
  if (await tokenStorage.isLoggedIn()) {
    try {
      await authRepository.fetchMe();
    } catch (_) {
      await tokenStorage.clear();
      appRouter.setCurrentUser(null);
    }
  }

  // Jangan biarkan exception build menghasilkan layar putih: tampilkan error.
  ErrorWidget.builder = (details) => Material(
        child: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Text(
                'Terjadi error pada tampilan:\n${details.exceptionAsString()}',
                style: const TextStyle(color: Colors.red, fontSize: 13),
              ),
            ),
          ),
        ),
      );

  runApp(GroceriaApp(router: appRouter.router));
}

class GroceriaApp extends StatelessWidget {
  const GroceriaApp({super.key, required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Groceria',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      routerConfig: router,
    );
  }
}
