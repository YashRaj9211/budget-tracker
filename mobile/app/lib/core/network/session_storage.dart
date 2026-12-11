import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:flutter_app/core/error/exceptions.dart';

/// A change of the stored session.
final class SessionChange {
  const SessionChange.signedIn(String this.userJson) : expired = false;

  const SessionChange.signedOut({this.expired = false}) : userJson = null;

  /// The signed-in user's JSON, or null when signed out.
  final String? userJson;

  /// True when the session ended because the token could not be refreshed.
  final bool expired;
}

/// Keeps the JWT and the signed-in user's JSON in secure storage. The API has
/// no "get me" endpoint, so the stored user is the only copy.
class SessionStorage {
  SessionStorage(this._storage);

  static const String _tokenKey = 'session_token';
  static const String _userKey = 'session_user';

  final FlutterSecureStorage _storage;
  final StreamController<SessionChange> _changes =
      StreamController<SessionChange>.broadcast();

  String? _cachedToken;
  bool _isTokenLoaded = false;

  Stream<SessionChange> get changes => _changes.stream;

  Future<String?> readToken() async {
    if (_isTokenLoaded) {
      return _cachedToken;
    }
    try {
      _cachedToken = await _storage.read(key: _tokenKey);
      _isTokenLoaded = true;
      return _cachedToken;
    } on Exception {
      throw const CacheException();
    }
  }

  Future<String?> readUserJson() async {
    try {
      return await _storage.read(key: _userKey);
    } on Exception {
      throw const CacheException();
    }
  }

  Future<void> save({required String token, required String userJson}) async {
    try {
      await _storage.write(key: _tokenKey, value: token);
      await _storage.write(key: _userKey, value: userJson);
    } on Exception {
      throw const CacheException();
    }
    _cachedToken = token;
    _isTokenLoaded = true;
    _changes.add(SessionChange.signedIn(userJson));
  }

  Future<void> clear({bool expired = false}) async {
    _cachedToken = null;
    _isTokenLoaded = true;
    try {
      await _storage.delete(key: _tokenKey);
      await _storage.delete(key: _userKey);
    } on Exception {
      throw const CacheException();
    } finally {
      _changes.add(SessionChange.signedOut(expired: expired));
    }
  }

  Future<void> dispose() => _changes.close();
}
