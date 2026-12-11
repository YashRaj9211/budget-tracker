import 'package:flutter_app/core/error/exceptions.dart';
import 'package:flutter_app/features/auth/data/models/user_model.dart';

/// `{token, user}`: login, sign-up, verify-otp and refresh responses.
class AuthResponseModel {
  const AuthResponseModel({required this.token, required this.user});

  factory AuthResponseModel.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const ParsingException();
    }
    final token = json[_token];
    final user = json[_user];
    if (token is! String || token.isEmpty || user is! Map<String, dynamic>) {
      throw const ParsingException();
    }
    return AuthResponseModel(token: token, user: UserModel.fromJson(user));
  }

  static const String _token = 'token';
  static const String _user = 'user';

  final String token;
  final UserModel user;
}
