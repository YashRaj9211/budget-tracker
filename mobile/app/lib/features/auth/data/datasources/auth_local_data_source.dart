import 'dart:convert';

import 'package:flutter_app/core/error/exceptions.dart';
import 'package:flutter_app/core/network/session_storage.dart';
import 'package:flutter_app/features/auth/data/models/auth_response_model.dart';
import 'package:flutter_app/features/auth/data/models/user_model.dart';

/// The saved session: token and user JSON in secure storage.
abstract interface class AuthLocalDataSource {
  Future<UserModel?> readUser();

  /// Emits the user after each sign-in, or null after sign-out. The flag is
  /// true when the session expired.
  Stream<({UserModel? user, bool expired})> watchSession();

  Future<void> saveSession(AuthResponseModel response);

  Future<void> clearSession();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  const AuthLocalDataSourceImpl(this._sessionStorage);

  final SessionStorage _sessionStorage;

  @override
  Future<UserModel?> readUser() async {
    final token = await _sessionStorage.readToken();
    final userJson = await _sessionStorage.readUserJson();
    if (token == null || userJson == null) {
      return null;
    }
    final user = _parseUser(userJson);
    if (user == null) {
      // An unreadable copy is dropped; the user signs in again.
      await _sessionStorage.clear();
    }
    return user;
  }

  @override
  Stream<({UserModel? user, bool expired})> watchSession() =>
      _sessionStorage.changes.map((change) {
        final json = change.userJson;
        return (
          user: json == null ? null : _parseUser(json),
          expired: change.expired,
        );
      });

  @override
  Future<void> saveSession(AuthResponseModel response) => _sessionStorage.save(
    token: response.token,
    userJson: jsonEncode(response.user.toJson()),
  );

  @override
  Future<void> clearSession() => _sessionStorage.clear();

  UserModel? _parseUser(String json) {
    try {
      final decoded = jsonDecode(json);
      return decoded is Map<String, dynamic>
          ? UserModel.fromJson(decoded)
          : null;
    } on FormatException {
      return null;
    } on ParsingException {
      return null;
    }
  }
}
