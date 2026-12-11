/// Typed exceptions thrown by the data layer. Repositories turn them into
/// [Failure]s; nothing above the repository sees these.
sealed class AppException implements Exception {
  const AppException([this.serverMessage]);

  /// The server's `error` (or `message`) text, when it sent one.
  final String? serverMessage;
}

/// No connection, DNS failure, or the server could not be reached.
final class NetworkException extends AppException {
  const NetworkException();
}

/// Connect, send or receive timed out. For a create the outcome is unknown.
final class RequestTimeoutException extends AppException {
  const RequestTimeoutException();
}

/// 401 / 403 from the server.
final class UnauthorizedException extends AppException {
  const UnauthorizedException({this.statusCode, String? serverMessage})
    : super(serverMessage);

  final int? statusCode;
}

/// 404 from the server.
final class NotFoundException extends AppException {
  const NotFoundException([super.serverMessage]);
}

/// Any other 4xx. The server's message is readable and safe to show.
final class ClientException extends AppException {
  const ClientException({required this.statusCode, String? serverMessage})
    : super(serverMessage);

  final int statusCode;
}

/// 5xx. The body can contain raw database text, so it is never shown.
final class ServerException extends AppException {
  const ServerException({required this.statusCode});

  final int statusCode;
}

/// The request was cancelled through a cancel token.
final class RequestCancelledException extends AppException {
  const RequestCancelledException();
}

/// The response could not be parsed into the expected shape.
final class ParsingException extends AppException {
  const ParsingException();
}

/// Local storage (secure storage or Drift) failed.
final class CacheException extends AppException {
  const CacheException();
}
