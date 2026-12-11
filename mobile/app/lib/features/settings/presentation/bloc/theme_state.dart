import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/error/failures.dart';
import 'package:flutter_app/features/settings/domain/entities/theme_preference.dart';

enum ThemeStatus { initial, loaded, failure }

final class ThemeState extends Equatable {
  const ThemeState({
    this.status = ThemeStatus.initial,
    this.preference = ThemePreference.system,
    this.failure,
  });

  final ThemeStatus status;
  final ThemePreference preference;

  /// Set when saving the preference failed.
  final Failure? failure;

  ThemeState copyWith({
    ThemeStatus? status,
    ThemePreference? preference,
    Failure? failure,
  }) {
    return ThemeState(
      status: status ?? this.status,
      preference: preference ?? this.preference,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [status, preference, failure];
}
