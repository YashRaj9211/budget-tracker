import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/settings/domain/entities/theme_preference.dart';

abstract interface class SettingsRepository {
  Stream<ThemePreference> watchThemePreference();

  Future<Result<void>> saveThemePreference(ThemePreference preference);
}
