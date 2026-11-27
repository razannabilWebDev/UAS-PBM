import 'package:shared_preferences/shared_preferences.dart';

/// Konfigurasi runtime yang bisa diubah dari halaman pengaturan.
///
/// Base URL tidak di-hardcode: saat development alamat bisa berupa IP LAN,
/// ngrok, atau HTTPS. Nilai default hanya fallback saat pertama kali jalan.
class AppConfig {
  AppConfig._();

  static const String _baseUrlKey = 'api_base_url';
  // Wi-Fi di mesin ini mengaktifkan client isolation (HP tidak bisa menjangkau
  // IP LAN komputer), jadi default memakai quick tunnel Cloudflare.
  // URL quick tunnel berubah tiap restart → ganti lewat halaman Pengaturan di HP.
  static const String defaultBaseUrl =
      'https://spas-crop-ide-televisions.trycloudflare.com/groceria/api';

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  static String get baseUrl {
    return _prefs?.getString(_baseUrlKey) ?? defaultBaseUrl;
  }

  static Future<void> setBaseUrl(String url) async {
    final normalized = url.trim().replaceAll(RegExp(r'/+$'), '');
    if (normalized.isEmpty) {
      throw ArgumentError('Base URL tidak boleh kosong.');
    }
    await _prefs!.setString(_baseUrlKey, normalized);
  }
}
