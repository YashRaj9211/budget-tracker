import 'package:dio/dio.dart';

import 'package:flutter_app/core/constants/app_config.dart';

/// Repeats idempotent requests (GET) after a network error or timeout, with
/// a growing delay. Writes are never repeated here: the server cannot spot a
/// repeated create.
class RetryInterceptor extends Interceptor {
  RetryInterceptor({required this._dio});

  static const String _attemptKey = 'retry_attempt';
  static const String _get = 'GET';

  final Dio _dio;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final attempt = (options.extra[_attemptKey] as int?) ?? 0;
    if (!_isTransient(err) ||
        options.method.toUpperCase() != _get ||
        attempt >= AppConfig.maxRetries) {
      handler.next(err);
      return;
    }
    await Future<void>.delayed(AppConfig.retryBaseDelay * (attempt + 1));
    options.extra[_attemptKey] = attempt + 1;
    try {
      handler.resolve(await _dio.fetch<dynamic>(options));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  bool _isTransient(DioException err) => switch (err.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.connectionError => true,
    _ => false,
  };
}
