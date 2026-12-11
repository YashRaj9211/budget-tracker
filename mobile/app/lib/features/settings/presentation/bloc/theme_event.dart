import 'package:equatable/equatable.dart';

import 'package:flutter_app/features/settings/domain/entities/theme_preference.dart';

sealed class ThemeEvent extends Equatable {
  const ThemeEvent();

  @override
  List<Object?> get props => const [];
}

/// Starts following the saved preference.
final class WatchThemePreference extends ThemeEvent {
  const WatchThemePreference();
}

final class ChangeThemePreference extends ThemeEvent {
  const ChangeThemePreference(this.preference);

  final ThemePreference preference;

  @override
  List<Object?> get props => [preference];
}
