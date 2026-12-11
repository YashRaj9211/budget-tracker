import 'package:flutter_app/core/database/daos/app_settings_dao.dart';
import 'package:flutter_app/core/error/exceptions.dart';

abstract interface class SettingsLocalDataSource {
  Stream<String?> watchThemePreference();

  Future<void> saveThemePreference(String value);
}

class SettingsLocalDataSourceImpl implements SettingsLocalDataSource {
  const SettingsLocalDataSourceImpl(this._dao);

  static const String _themeKey = 'theme_preference';

  final AppSettingsDao _dao;

  @override
  Stream<String?> watchThemePreference() => _dao.watchValue(_themeKey);

  @override
  Future<void> saveThemePreference(String value) async {
    try {
      await _dao.writeValue(_themeKey, value);
    } on Exception {
      throw const CacheException();
    }
  }
}
