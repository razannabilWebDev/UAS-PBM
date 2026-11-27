import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'api_client.dart';
import '../features/auth/auth_repository.dart';
import '../features/auth/forgot_password_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/password_reset_repository.dart';
import '../features/barang/barang_repository.dart';
import '../features/barang/barang_screen.dart';
import '../features/home/home_screen.dart';
import '../features/kasir/kasir_repository.dart';
import '../features/kasir/kasir_screen.dart';
import '../features/kasir/riwayat_screen.dart';
import '../features/laporan/laporan_repository.dart';
import '../features/laporan/laporan_screen.dart';
import '../features/pembelian/pembelian_repository.dart';
import '../features/pembelian/pembelian_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/user/user_repository.dart';
import '../features/user/user_screen.dart';
import '../models/user.dart';
import 'token_storage.dart';

class AppRouter {
  AppRouter(
    this._tokenStorage,
    this._authRepository,
    this._barangRepository,
    this._apiClient,
    this._pembelianRepository,
    this._kasirRepository,
    this._userRepository,
    this._passwordResetRepository,
    this._laporanRepository,
  );

  final TokenStorage _tokenStorage;
  final AuthRepository _authRepository;
  final BarangRepository _barangRepository;
  final ApiClient _apiClient;
  final PembelianRepository _pembelianRepository;
  final KasirRepository _kasirRepository;
  final UserRepository _userRepository;
  final PasswordResetRepository _passwordResetRepository;
  final LaporanRepository _laporanRepository;
  AppUser? _currentUser;

  /// Diisi setelah login / `/auth/me` agar guard role akurat.
  void setCurrentUser(AppUser? user) => _currentUser = user;

  late final GoRouter router = GoRouter(
    initialLocation: '/login',
    redirect: (context, state) async {
      final loggedIn = await _tokenStorage.isLoggedIn();
      final location = state.matchedLocation;
      final isAuthScreen =
          location == '/login' || location == '/forgot-password' || location == '/settings';

      if (!loggedIn && !isAuthScreen) return '/login';
      if (loggedIn && location == '/login') return '/home';

      if (loggedIn) {
        final user = _currentUser;
        if (user != null) {
          if (state.matchedLocation.startsWith('/admin') && !user.isAdmin) {
            return '/home';
          }
          if (state.matchedLocation.startsWith('/kasir') && !user.isKasir) {
            return '/home';
          }
        }
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => LoginScreen(auth: _authRepository),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => ForgotPasswordScreen(
          repo: _passwordResetRepository,
          apiClient: _apiClient,
        ),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => SettingsScreen(apiClient: _apiClient),
      ),
      GoRoute(
        path: '/admin/laporan',
        builder: (context, state) => _currentUser == null
            ? const Scaffold(body: Center(child: CircularProgressIndicator()))
            : LaporanScreen(repo: _laporanRepository),
      ),
      GoRoute(
        path: '/admin/user',
        builder: (context, state) => _currentUser == null
            ? const Scaffold(body: Center(child: CircularProgressIndicator()))
            : UserScreen(repo: _userRepository),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => _currentUser == null
            ? const Scaffold(body: Center(child: CircularProgressIndicator()))
            : HomeScreen(
                user: _currentUser!,
                onLogout: _authRepository.logout,
              ),
      ),
      GoRoute(
        path: '/admin/barang',
        builder: (context, state) => _currentUser == null
            ? const Scaffold(body: Center(child: CircularProgressIndicator()))
            : BarangScreen(repo: _barangRepository, user: _currentUser!),
      ),
      GoRoute(
        path: '/admin/pembelian',
        builder: (context, state) => _currentUser == null
            ? const Scaffold(body: Center(child: CircularProgressIndicator()))
            : PembelianScreen(repo: _pembelianRepository),
      ),
      GoRoute(
        path: '/kasir/riwayat',
        builder: (context, state) => _currentUser == null
            ? const Scaffold(body: Center(child: CircularProgressIndicator()))
            : RiwayatTransaksiScreen(repo: _kasirRepository),
      ),
      GoRoute(
        path: '/kasir/transaksi',
        builder: (context, state) => _currentUser == null
            ? const Scaffold(body: Center(child: CircularProgressIndicator()))
            : KasirScreen(repo: _kasirRepository),
      ),
    ],
  );
}

