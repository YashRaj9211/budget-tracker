import 'package:dio/dio.dart';

import 'package:flutter_app/core/error/exceptions.dart';
import 'package:flutter_app/core/error/failure_mapper.dart';
import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:flutter_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:flutter_app/features/auth/data/models/auth_response_model.dart';
import 'package:flutter_app/features/auth/domain/entities/auth_session.dart';
import 'package:flutter_app/features/auth/domain/entities/signup_details.dart';
import 'package:flutter_app/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_app/features/auth/domain/entities/username_availability.dart';
import 'package:flutter_app/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required AuthLocalDataSource localDataSource,
  }) : _remote = remoteDataSource,
       _local = localDataSource;

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;

  /// Only the latest username check matters; older ones are cancelled.
  CancelToken? _usernameCheckToken;

  @override
  Future<AuthSession> currentSession() async {
    try {
      final user = await _local.readUser();
      return user == null ? const SignedOut() : SignedIn(user.toEntity());
    } on AppException {
      return const SignedOut();
    }
  }

  @override
  Stream<AuthSession> watchSession() => _local.watchSession().map((change) {
    final user = change.user;
    return user == null
        ? SignedOut(expired: change.expired)
        : SignedIn(user.toEntity());
  });

  @override
  Future<Result<UserEntity>> logInWithPassword({
    required String email,
    required String password,
  }) => _signIn(() => _remote.logIn(email: email, password: password));

  @override
  Future<Result<void>> requestLoginCode(String email) =>
      _guard(() => _remote.requestLoginCode(email));

  @override
  Future<Result<UserEntity>> verifyLoginCode({
    required String email,
    required String code,
  }) => _signIn(() => _remote.verifyLoginCode(email: email, code: code));

  @override
  Future<Result<UsernameAvailability>> checkUsername(String username) {
    _usernameCheckToken?.cancel();
    final token = CancelToken();
    _usernameCheckToken = token;
    return _guard(() async {
      final model = await _remote.checkUsername(username, cancelToken: token);
      return model.toEntity();
    });
  }

  @override
  Future<Result<void>> requestSignupCode({
    required String email,
    required String username,
  }) =>
      _guard(() => _remote.requestSignupCode(email: email, username: username));

  @override
  Future<Result<UserEntity>> signUp({
    required SignupDetails details,
    required String code,
  }) => _signIn(
    () => _remote.signUp(
      name: details.name,
      username: details.username,
      email: details.email,
      password: details.password,
      code: code,
      phone: details.phone,
    ),
  );

  @override
  Future<Result<void>> logOut() => _guard(_local.clearSession);

  /// Saves the session, which signs the user in app-wide.
  Future<Result<UserEntity>> _signIn(
    Future<AuthResponseModel> Function() request,
  ) => _guard(() async {
    final response = await request();
    await _local.saveSession(response);
    return response.user.toEntity();
  });

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } on AppException catch (error) {
      return Failed(mapExceptionToFailure(error));
    }
  }
}
