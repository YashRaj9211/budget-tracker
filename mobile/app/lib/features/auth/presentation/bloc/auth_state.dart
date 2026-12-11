import 'package:equatable/equatable.dart';

import 'package:flutter_app/features/auth/domain/entities/auth_session.dart';
import 'package:flutter_app/features/auth/domain/entities/user_entity.dart';

enum AuthStatus { authenticated, unauthenticated }

final class AuthState extends Equatable {
  const AuthState({
    required this.status,
    this.user,
    this.isSessionExpired = false,
  });

  factory AuthState.fromSession(AuthSession session) => switch (session) {
    SignedIn(:final user) => AuthState(
      status: AuthStatus.authenticated,
      user: user,
    ),
    SignedOut(:final expired) => AuthState(
      status: AuthStatus.unauthenticated,
      isSessionExpired: expired,
    ),
  };

  final AuthStatus status;
  final UserEntity? user;

  /// True when the session ended because the token could not be refreshed.
  final bool isSessionExpired;

  bool get isAuthenticated => status == AuthStatus.authenticated;

  @override
  List<Object?> get props => [status, user, isSessionExpired];
}
