import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import 'package:flutter_app/features/auth/domain/entities/auth_session.dart';
import 'package:flutter_app/features/auth/domain/usecases/log_out_use_case.dart';
import 'package:flutter_app/features/auth/domain/usecases/watch_session_use_case.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_state.dart';

/// App-wide session. The router redirects from this state.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required AuthSession initialSession,
    required this._watchSessionUseCase,
    required this._logOutUseCase,
  }) : super(AuthState.fromSession(initialSession)) {
    on<WatchAuthSession>(_onWatch, transformer: restartable());
    on<LogOut>(_onLogOut, transformer: droppable());
  }

  final WatchSessionUseCase _watchSessionUseCase;
  final LogOutUseCase _logOutUseCase;

  Future<void> _onWatch(WatchAuthSession event, Emitter<AuthState> emit) {
    return emit.forEach(_watchSessionUseCase(), onData: AuthState.fromSession);
  }

  /// Signing out clears storage, and the session stream then reports it.
  Future<void> _onLogOut(LogOut event, Emitter<AuthState> emit) async {
    await _logOutUseCase();
  }
}
