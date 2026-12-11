import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'package:flutter_app/core/constants/app_config.dart';
import 'package:flutter_app/core/network/auth_interceptor.dart';
import 'package:flutter_app/core/network/logging_interceptor.dart';
import 'package:flutter_app/core/network/retry_interceptor.dart';
import 'package:flutter_app/core/network/session_storage.dart';

const String _https = 'https';

BaseOptions _baseOptions() => BaseOptions(
  baseUrl: AppConfig.apiUrl,
  connectTimeout: AppConfig.connectTimeout,
  receiveTimeout: AppConfig.receiveTimeout,
  sendTimeout: AppConfig.sendTimeout,
  contentType: Headers.jsonContentType,
  responseType: ResponseType.json,
);

/// Release builds talk to HTTPS only. Plain HTTP is allowed in debug for a
/// local backend.
void ensureSecureApiUrl() {
  if (kReleaseMode && Uri.parse(AppConfig.apiUrl).scheme != _https) {
    throw StateError('API_URL must use HTTPS in release builds.');
  }
}

/// Dio without auth or retries: used for the token refresh and the single
/// repeat after a refresh.
Dio createPlainDio() {
  final dio = Dio(_baseOptions());
  if (kDebugMode) {
    dio.interceptors.add(LoggingInterceptor());
  }
  return dio;
}

/// The app's API client.
Dio createApiDio({
  required SessionStorage sessionStorage,
  required Dio plainDio,
}) {
  final dio = Dio(_baseOptions());
  dio.interceptors.addAll([
    AuthInterceptor(sessionStorage: sessionStorage, plainDio: plainDio),
    RetryInterceptor(dio: dio),
    if (kDebugMode) LoggingInterceptor(),
  ]);
  return dio;
}
