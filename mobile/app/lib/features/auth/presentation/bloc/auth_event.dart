import 'package:equatable/equatable.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => const [];
}

/// Starts following sign-ins, sign-outs and session expiry.
final class WatchAuthSession extends AuthEvent {
  const WatchAuthSession();
}

final class LogOut extends AuthEvent {
  const LogOut();
}
