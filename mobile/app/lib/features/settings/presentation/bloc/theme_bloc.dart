import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/settings/domain/usecases/save_theme_preference_use_case.dart';
import 'package:flutter_app/features/settings/domain/usecases/watch_theme_preference_use_case.dart';
import 'package:flutter_app/features/settings/presentation/bloc/theme_event.dart';
import 'package:flutter_app/features/settings/presentation/bloc/theme_state.dart';

/// App-wide theme preference. The saved value is the source of truth: a
/// change is written to Drift and comes back through the watch stream.
class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  ThemeBloc({
    required this._watchThemePreferenceUseCase,
    required this._saveThemePreferenceUseCase,
  }) : super(const ThemeState()) {
    on<WatchThemePreference>(_onWatch, transformer: restartable());
    on<ChangeThemePreference>(_onChange, transformer: sequential());
  }

  final WatchThemePreferenceUseCase _watchThemePreferenceUseCase;
  final SaveThemePreferenceUseCase _saveThemePreferenceUseCase;

  Future<void> _onWatch(WatchThemePreference event, Emitter<ThemeState> emit) {
    return emit.forEach(
      _watchThemePreferenceUseCase(),
      onData: (preference) =>
          state.copyWith(status: ThemeStatus.loaded, preference: preference),
    );
  }

  Future<void> _onChange(
    ChangeThemePreference event,
    Emitter<ThemeState> emit,
  ) async {
    final result = await _saveThemePreferenceUseCase(event.preference);
    if (result case Failed(:final failure)) {
      emit(state.copyWith(status: ThemeStatus.failure, failure: failure));
    }
  }
}
