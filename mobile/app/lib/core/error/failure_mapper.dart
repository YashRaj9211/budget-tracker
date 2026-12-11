import 'package:flutter_app/core/error/exceptions.dart';
import 'package:flutter_app/core/error/failures.dart';

/// Converts anything thrown in the data layer into a [Failure].
Failure mapExceptionToFailure(Object error) {
  return switch (error) {
    NetworkException() => const NetworkFailure(),
    RequestTimeoutException() => const TimeoutFailure(),
    UnauthorizedException(:final serverMessage) => UnauthorizedFailure(
      serverMessage: serverMessage,
    ),
    NotFoundException(:final serverMessage) => NotFoundFailure(
      serverMessage: serverMessage,
    ),
    ClientException(:final statusCode, :final serverMessage) =>
      ValidationFailure(serverMessage: serverMessage, statusCode: statusCode),
    ServerException() => const ServerFailure(),
    RequestCancelledException() => const UnexpectedFailure(),
    ParsingException() => const ParsingFailure(),
    CacheException() => const CacheFailure(),
    FormatException() || TypeError() => const ParsingFailure(),
    _ => const UnexpectedFailure(),
  };
}
