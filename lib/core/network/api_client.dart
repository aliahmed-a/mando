import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../storage/token_storage.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(this._tokenStorage)
      : dio = Dio(
          BaseOptions(
            baseUrl: AppConfig.baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
          ),
        ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokenStorage.readToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) => handler.next(_mapError(error)),
      ),
    );
  }

  final Dio dio;
  final TokenStorage _tokenStorage;

  DioException _mapError(DioException error) {
    final data = error.response?.data;

    if (data is Map<String, dynamic> && data['message'] is String) {
      return error.copyWith(
        error: ApiException(
          code: data['code'] as String? ?? 'unknown_error',
          message: data['message'] as String,
          statusCode: error.response?.statusCode,
          errors: (data['errors'] as Map<String, dynamic>?)?.map(
            (key, value) => MapEntry(key, List<String>.from(value as List)),
          ),
        ),
      );
    }

    return error.copyWith(
      error: ApiException(
        code: 'network_error',
        message: error.message ?? 'Something went wrong. Please try again.',
        statusCode: error.response?.statusCode,
      ),
    );
  }
}

/// Runs an API call, translating a failed [DioException] into the
/// [ApiException] produced by [ApiClient]'s error interceptor.
Future<T> runApiCall<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on DioException catch (e) {
    if (e.error is ApiException) throw e.error as ApiException;
    throw ApiException(code: 'network_error', message: e.message ?? 'Something went wrong. Please try again.');
  }
}
