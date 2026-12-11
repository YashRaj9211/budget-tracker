import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/settings/domain/entities/theme_preference.dart';
import 'package:flutter_app/features/settings/domain/repositories/settings_repository.dart';

class SaveThemePreferenceUseCase {
  const SaveThemePreferenceUseCase(this._repository);

  final SettingsRepository _repository;

  Future<Result<void>> call(ThemePreference preference) =>
      _repository.saveThemePreference(preference);
}
