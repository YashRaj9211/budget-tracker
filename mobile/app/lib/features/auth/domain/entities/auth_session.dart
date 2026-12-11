import 'package:equatable/equatable.dart';

import 'package:flutter_app/features/auth/domain/entities/user_entity.dart';

/// Whether someone is signed in on this device.
sealed class AuthSession extends Equatable {
  const AuthSession();
}

final class SignedIn extends AuthSession {
  const SignedIn(this.user);

  final UserEntity user;

  @override
  List<Object?> get props => [user];
}

final class SignedOut extends AuthSession {
  const SignedOut({this.expired = false});

  /// True when the token could not be refreshed.
  final bool expired;

  @override
  List<Object?> get props => [expired];
}
