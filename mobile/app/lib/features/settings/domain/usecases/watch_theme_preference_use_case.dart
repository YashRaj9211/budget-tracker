import 'package:flutter_app/features/settings/domain/entities/theme_preference.dart';
import 'package:flutter_app/features/settings/domain/repositories/settings_repository.dart';

class WatchThemePreferenceUseCase {
  const WatchThemePreferenceUseCase(this._repository);

  final SettingsRepository _repository;

  Stream<ThemePreference> call() => _repository.watchThemePreference();
}
