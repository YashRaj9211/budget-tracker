import 'dart:convert';

import 'package:dio/dio.dart';

import 'package:flutter_app/core/constants/api_endpoints.dart';
import 'package:flutter_app/core/network/session_storage.dart';

/// Adds the bearer token to private calls and refreshes it once on a 401.
///
/// Errors are queued ([QueuedInterceptor]), so parallel 401s cause exactly
/// one refresh: later ones see the new token and only repeat their request.
/// A refresh that fails with 400/401 ends the session; one that fails
/// because of the network or a 5xx keeps it (never log out offline).
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({required this._sessionStorage, required this._plainDio});

  static const String _authHeader = 'Authorization';
  static const String _bearerPrefix = 'Bearer ';
  static const String _usedTokenKey = 'auth_used_token';
  static const String _retriedKey = 'auth_retried';
  static const String _tokenField = 'token';
  static const String _userField = 'user';
  static const int _unauthorized = 401;
  static const int _badRequest = 400;

  final SessionStorage _sessionStorage;

  /// Dio without this interceptor, for the refresh call and the one repeat.
  final Dio _plainDio;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (_isPrivate(options)) {
      final token = await _sessionStorage.readToken();
      if (token != null) {
        options.headers[_authHeader] = '$_bearerPrefix$token';
        options.extra[_usedTokenKey] = token;
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final isRetryable =
        err.response?.statusCode == _unauthorized &&
        _isPrivate(options) &&
        options.extra[_retriedKey] != true;
    if (!isRetryable) {
      handler.next(err);
      return;
    }

    final currentToken = await _sessionStorage.readToken();
    if (currentToken == null) {
      handler.next(err);
      return;
    }

    var token = currentToken;
    if (currentToken == options.extra[_usedTokenKey]) {
      try {
        token = await _refresh(currentToken);
      } on DioException catch (refreshError) {
        final status = refreshError.response?.statusCode;
        if (status == _badRequest || status == _unauthorized) {
          await _sessionStorage.clear(expired: true);
          handler.next(err);
        } else {
          handler.next(refreshError);
        }
        return;
      }
    }

    // A 401 means nothing was saved, so repeating once is safe for POST too.
    options
      ..headers[_authHeader] = '$_bearerPrefix$token'
      ..extra[_retriedKey] = true;
    try {
      handler.resolve(await _plainDio.fetch<dynamic>(options));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  Future<String> _refresh(String token) async {
    final response = await _plainDio.post<Map<String, dynamic>>(
      ApiEndpoints.refreshToken,
      data: {_tokenField: token},
    );
    final body = response.data;
    final newToken = body?[_tokenField];
    final user = body?[_userField];
    if (newToken is! String || user is! Map<String, dynamic>) {
      throw DioException.badResponse(
        statusCode: _unauthorized,
        requestOptions: response.requestOptions,
        response: response,
      );
    }
    await _sessionStorage.save(token: newToken, userJson: jsonEncode(user));
    return newToken;
  }

  bool _isPrivate(RequestOptions options) =>
      options.path.startsWith(ApiEndpoints.privatePrefix);
}
