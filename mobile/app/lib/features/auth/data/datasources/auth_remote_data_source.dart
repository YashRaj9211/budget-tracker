import 'package:dio/dio.dart';

import 'package:flutter_app/core/constants/api_endpoints.dart';
import 'package:flutter_app/core/network/dio_exception_mapper.dart';
import 'package:flutter_app/features/auth/data/models/auth_response_model.dart';
import 'package:flutter_app/features/auth/data/models/username_availability_model.dart';

abstract interface class AuthRemoteDataSource {
  Future<AuthResponseModel> logIn({
    required String email,
    required String password,
  });

  Future<void> requestLoginCode(String email);

  Future<AuthResponseModel> verifyLoginCode({
    required String email,
    required String code,
  });

  Future<UsernameAvailabilityModel> checkUsername(
    String username, {
    CancelToken? cancelToken,
  });

  Future<void> requestSignupCode({
    required String email,
    required String username,
  });

  Future<AuthResponseModel> signUp({
    required String name,
    required String username,
    required String email,
    required String password,
    required String code,
    String? phone,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._dio);

  static const String _email = 'email';
  static const String _password = 'password';
  static const String _code = 'code';
  static const String _name = 'name';
  static const String _username = 'username';
  static const String _phone = 'phone';

  final Dio _dio;

  @override
  Future<AuthResponseModel> logIn({
    required String email,
    required String password,
  }) => runApiCall(() async {
    final response = await _dio.post<Object?>(
      ApiEndpoints.login,
      data: {_email: email, _password: password},
    );
    return AuthResponseModel.fromJson(response.data);
  });

  @override
  Future<void> requestLoginCode(String email) => runApiCall(() async {
    await _dio.post<Object?>(
      ApiEndpoints.requestLoginCode,
      data: {_email: email},
    );
  });

  @override
  Future<AuthResponseModel> verifyLoginCode({
    required String email,
    required String code,
  }) => runApiCall(() async {
    final response = await _dio.post<Object?>(
      ApiEndpoints.verifyLoginCode,
      data: {_email: email, _code: code},
    );
    return AuthResponseModel.fromJson(response.data);
  });

  @override
  Future<UsernameAvailabilityModel> checkUsername(
    String username, {
    CancelToken? cancelToken,
  }) => runApiCall(() async {
    final response = await _dio.get<Object?>(
      ApiEndpoints.usernameAvailable,
      queryParameters: {ApiEndpoints.usernameParam: username},
      cancelToken: cancelToken,
    );
    return UsernameAvailabilityModel.fromJson(response.data);
  });

  @override
  Future<void> requestSignupCode({
    required String email,
    required String username,
  }) => runApiCall(() async {
    await _dio.post<Object?>(
      ApiEndpoints.requestSignupCode,
      data: {_email: email, _username: username},
    );
  });

  @override
  Future<AuthResponseModel> signUp({
    required String name,
    required String username,
    required String email,
    required String password,
    required String code,
    String? phone,
  }) => runApiCall(() async {
    final response = await _dio.post<Object?>(
      ApiEndpoints.signup,
      data: {
        _name: name,
        _username: username,
        _email: email,
        _password: password,
        _code: code,
        _phone: ?phone,
      },
    );
    return AuthResponseModel.fromJson(response.data);
  });
}
