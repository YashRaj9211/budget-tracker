import 'package:flutter_app/core/error/exceptions.dart';
import 'package:flutter_app/core/error/failure_mapper.dart';
import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:flutter_app/features/settings/domain/entities/theme_preference.dart';
import 'package:flutter_app/features/settings/domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this._localDataSource);

  final SettingsLocalDataSource _localDataSource;

  @override
  Stream<ThemePreference> watchThemePreference() =>
      _localDataSource.watchThemePreference().map(ThemePreference.fromString);

  @override
  Future<Result<void>> saveThemePreference(ThemePreference preference) async {
    try {
      await _localDataSource.saveThemePreference(preference.value);
      return const Success(null);
    } on AppException catch (error) {
      return Failed(mapExceptionToFailure(error));
    }
  }
}
