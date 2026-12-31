import 'package:equatable/equatable.dart';

/// Domain-level failure returned by repositories and use cases. The
/// presentation layer maps each type to a localized message.
sealed class Failure extends Equatable {
  const Failure();

  @override
  List<Object?> get props => const [];
}

final class NetworkFailure extends Failure {
  const NetworkFailure();
}

final class TimeoutFailure extends Failure {
  const TimeoutFailure();
}

/// 5xx. Never carries the server text.
final class ServerFailure extends Failure {
  const ServerFailure();
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({this.serverMessage});

  final String? serverMessage;

  @override
  List<Object?> get props => [serverMessage];
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure({this.serverMessage});

  final String? serverMessage;

  @override
  List<Object?> get props => [serverMessage];
}

/// Local storage failed.
final class CacheFailure extends Failure {
  const CacheFailure();
}

/// Input rejected, by the server (4xx with a readable message) or by a
/// domain rule ([reason]).
final class ValidationFailure extends Failure {
  const ValidationFailure({this.reason, this.serverMessage, this.statusCode});

  final ValidationReason? reason;
  final String? serverMessage;
  final int? statusCode;

  @override
  List<Object?> get props => [reason, serverMessage, statusCode];
}

final class ParsingFailure extends Failure {
  const ParsingFailure();
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure();
}

/// Domain validation rules. Each maps to one localized message.
enum ValidationReason {
  nameRequired,
  usernameRequired,
  usernameInvalid,
  usernameUnavailable,
  emailRequired,
  emailInvalid,
  passwordRequired,
  passwordTooShort,
  codeIncomplete,
  identifierRequired,
  amountInvalid,
  budgetDatesInvalid,
  budgetLimitInvalid,
}
