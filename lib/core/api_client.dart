import 'package:dio/dio.dart';

import 'api_exception.dart';
import 'app_config.dart';
import 'token_storage.dart';

/// Client HTTP untuk REST API Groceria.
///
/// Semua endpoint mengembalikan envelope:
///   { "status": "success", "message": "...", "data": ... }
///   { "status": "error",   "message": "...", "data": null }
///
/// Kelas ini membuka envelope tersebut: sukses mengembalikan `data`,
/// gagal melempar [ApiException]. Token Bearer disisipkan otomatis.
class ApiClient {
  ApiClient(this._tokenStorage, {Dio? dio})
      : _dio = dio ?? Dio() {
    _dio.options = BaseOptions(
      baseUrl: AppConfig.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      headers: {'Content-Type': 'application/json'},
    );
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokenStorage.readToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
            // Apache/Laragon di mesin ini membuang header Authorization untuk
            // PHP; API menyediakan fallback X-API-TOKEN. Kirim keduanya.
            options.headers['X-API-TOKEN'] = token;
          }
          handler.next(options);
        },
        onError: (error, handler) {
          final status = error.response?.statusCode;
          final data = error.response?.data;
          final message = _extractMessage(data) ??
              error.message ??
              'Terjadi kesalahan jaringan.';
          handler.next(
            DioException(
              requestOptions: error.requestOptions,
              response: error.response,
              type: error.type,
              error: ApiException(message, statusCode: status),
            ),
          );
        },
      ),
    );
  }

  final Dio _dio;
  final TokenStorage _tokenStorage;

  /// Dipanggil router saat 401: hapus sesi & arahkan ke login.
  void Function()? onUnauthorized;

  /// Perbarui base URL setelah user mengubahnya di halaman pengaturan.
  void refreshBaseUrl() => _dio.options.baseUrl = AppConfig.baseUrl;

  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic data) parser,
  }) async {
    final data = await _request(
      () => _dio.get(path, queryParameters: queryParameters),
    );
    return parser(data);
  }

  Future<T> post<T>(
    String path, {
    Object? body,
    required T Function(dynamic data) parser,
  }) async {
    final data = await _request(() => _dio.post(path, data: body));
    return parser(data);
  }

  Future<T> put<T>(
    String path, {
    Object? body,
    required T Function(dynamic data) parser,
  }) async {
    final data = await _request(() => _dio.put(path, data: body));
    return parser(data);
  }

  Future<T> delete<T>(
    String path, {
    required T Function(dynamic data) parser,
  }) async {
    final data = await _request(() => _dio.delete(path));
    return parser(data);
  }

  Future<dynamic> _request(
    Future<Response<dynamic>> Function() send,
  ) async {
    try {
      final response = await send();
      final envelope = response.data;
      if (envelope is! Map<String, dynamic>) {
        throw const ApiException('Respons API tidak dikenali.');
      }
      if (envelope['status'] != 'success') {
        throw ApiException(
          _extractMessage(envelope) ?? 'Permintaan gagal.',
          statusCode: response.statusCode,
        );
      }
      return envelope['data'];
    } on DioException catch (e) {
      final apiError = e.error;
      if (apiError is ApiException) {
        if (apiError.isUnauthorized) {
          await _tokenStorage.clear();
          onUnauthorized?.call();
        }
        throw apiError;
      }
      throw ApiException(
        _extractMessage(e.response?.data) ?? e.message ?? 'Gagal terhubung ke server.',
        statusCode: e.response?.statusCode,
      );
    }
  }

  static String? _extractMessage(dynamic data) {
    if (data is Map && data['message'] is String) {
      return data['message'] as String;
    }
    return null;
  }
}
