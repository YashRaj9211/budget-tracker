import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/auth/domain/entities/auth_session.dart';
import 'package:flutter_app/features/auth/domain/entities/signup_details.dart';
import 'package:flutter_app/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_app/features/auth/domain/entities/username_availability.dart';

abstract interface class AuthRepository {
  /// The session saved on this device, or [SignedOut].
  Future<AuthSession> currentSession();

  /// Every later sign-in, sign-out and session expiry.
  Stream<AuthSession> watchSession();

  Future<Result<UserEntity>> logInWithPassword({
    required String email,
    required String password,
  });

  Future<Result<void>> requestLoginCode(String email);

  Future<Result<UserEntity>> verifyLoginCode({
    required String email,
    required String code,
  });

  Future<Result<UsernameAvailability>> checkUsername(String username);

  Future<Result<void>> requestSignupCode({
    required String email,
    required String username,
  });

  Future<Result<UserEntity>> signUp({
    required SignupDetails details,
    required String code,
  });

  /// Clears everything stored for the user. The server has no logout call.
  Future<Result<void>> logOut();
}
