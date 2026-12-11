import 'package:dio/dio.dart';

import 'package:flutter_app/core/utils/app_logger.dart';

/// Logs method, path, status and duration in debug builds. Headers, query
/// parameters and bodies are never logged (tokens, personal and money data).
class LoggingInterceptor extends Interceptor {
  static const String _startKey = 'log_started_at';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startKey] = DateTime.now();
    AppLogger.debug('→ ${options.method} ${options.path}');
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final options = response.requestOptions;
    AppLogger.debug(
      '← ${response.statusCode} ${options.method} ${options.path} '
      '(${_elapsed(options)} ms)',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final options = err.requestOptions;
    AppLogger.debug(
      '✕ ${err.response?.statusCode ?? err.type.name} ${options.method} '
      '${options.path} (${_elapsed(options)} ms)',
    );
    handler.next(err);
  }

  int _elapsed(RequestOptions options) {
    final started = options.extra[_startKey];
    return started is DateTime
        ? DateTime.now().difference(started).inMilliseconds
        : 0;
  }
}
