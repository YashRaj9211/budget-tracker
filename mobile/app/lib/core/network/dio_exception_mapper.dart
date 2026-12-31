import 'dart:io';

import 'package:dio/dio.dart';

import 'package:flutter_app/core/error/exceptions.dart';

const int _unauthorized = 401;
const int _forbidden = 403;
const int _notFound = 404;
const int _clientErrorMin = 400;
const int _serverErrorMin = 500;
const int _requestTimeout = 408;
const int _tooManyRequests = 429;

/// Runs a Dio call and turns every failure into a typed [AppException].
/// Remote data sources wrap each request in this.
Future<T> runApiCall<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on DioException catch (error) {
    throw mapDioException(error);
  } on AppException {
    rethrow;
  } on FormatException {
    throw const ParsingException();
  } on TypeError {
    throw const ParsingException();
  }
}

AppException mapDioException(DioException error) {
  final nested = error.error;
  if (nested is AppException) {
    return nested;
  }
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
      return const RequestTimeoutException();
    case DioExceptionType.connectionError:
    case DioExceptionType.badCertificate:
      return const NetworkException();
    case DioExceptionType.cancel:
      return const RequestCancelledException();
    case DioExceptionType.badResponse:
      return _mapStatus(error.response);
    case DioExceptionType.unknown:
      if (nested is SocketException || nested is HttpException) {
        return const NetworkException();
      }
      if (nested is FormatException) {
        return const ParsingException();
      }
      return error.response == null
          ? const NetworkException()
          : _mapStatus(error.response);
  }
}

AppException _mapStatus(Response<dynamic>? response) {
  final status = response?.statusCode ?? _serverErrorMin;
  final message = extractServerMessage(response?.data);
  // Busy or slow server: the request was fine, so it is tried again later like a 5xx.
  if (status >= _serverErrorMin ||
      status == _requestTimeout ||
      status == _tooManyRequests) {
    return ServerException(statusCode: status);
  }
  if (status == _unauthorized || status == _forbidden) {
    return UnauthorizedException(statusCode: status, serverMessage: message);
  }
  if (status == _notFound) {
    return NotFoundException(message);
  }
  if (status >= _clientErrorMin) {
    return ClientException(statusCode: status, serverMessage: message);
  }
  return ServerException(statusCode: status);
}

/// The body's `error`, then `message`. Unknown routes answer with plain
/// text, which is not shown.
String? extractServerMessage(Object? data) {
  if (data is Map) {
    final error = data['error'];
    if (error is String && error.trim().isNotEmpty) {
      return error.trim();
    }
    final message = data['message'];
    if (message is String && message.trim().isNotEmpty) {
      return message.trim();
    }
  }
  return null;
}
