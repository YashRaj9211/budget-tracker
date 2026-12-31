import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import 'package:flutter_app/core/constants/app_durations.dart';
import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/auth/domain/usecases/log_in_with_password_use_case.dart';
import 'package:flutter_app/features/auth/domain/usecases/request_login_code_use_case.dart';
import 'package:flutter_app/features/auth/domain/usecases/verify_login_code_use_case.dart';
import 'package:flutter_app/features/auth/domain/validators/auth_validator.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_form_types.dart';
import 'package:flutter_app/features/auth/presentation/bloc/login_event.dart';
import 'package:flutter_app/features/auth/presentation/bloc/login_state.dart';
import 'package:flutter_app/features/onboarding/domain/usecases/clear_starter_amount_use_case.dart';
import 'package:flutter_app/features/onboarding/domain/usecases/mark_intro_seen_use_case.dart';

/// Password and email-code sign-in. A successful sign-in saves the session,
/// and the app-wide AuthBloc then moves the user to Home.
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc({
    required this._logInWithPasswordUseCase,
    required this._requestLoginCodeUseCase,
    required this._verifyLoginCodeUseCase,
    required this._clearStarterAmountUseCase,
    required this._markIntroSeenUseCase,
  }) : super(const LoginState()) {
    on<ChangeLoginEmail>(_onChangeEmail);
    on<ChangeLoginPassword>(_onChangePassword);
    on<ToggleLoginPasswordVisibility>(_onTogglePasswordVisibility);
    on<ChangeLoginMethod>(_onChangeMethod);
    on<SubmitLogin>(_onSubmit, transformer: droppable());
    on<ChangeLoginCode>(_onChangeCode, transformer: sequential());
    on<ResendLoginCode>(_onResend, transformer: droppable());
    on<ReturnToLoginDetails>(_onReturnToDetails);
    on<StartLoginResendCountdown>(
      _onStartCountdown,
      transformer: restartable(),
    );
  }

  final LogInWithPasswordUseCase _logInWithPasswordUseCase;
  final RequestLoginCodeUseCase _requestLoginCodeUseCase;
  final VerifyLoginCodeUseCase _verifyLoginCodeUseCase;
  final ClearStarterAmountUseCase _clearStarterAmountUseCase;
  final MarkIntroSeenUseCase _markIntroSeenUseCase;

  void _onChangeEmail(ChangeLoginEmail event, Emitter<LoginState> emit) {
    emit(state.copyWith(email: event.email, clearFailure: true));
  }

  void _onChangePassword(ChangeLoginPassword event, Emitter<LoginState> emit) {
    emit(state.copyWith(password: event.password, clearFailure: true));
  }

  void _onTogglePasswordVisibility(
    ToggleLoginPasswordVisibility event,
    Emitter<LoginState> emit,
  ) {
    emit(state.copyWith(isPasswordVisible: !state.isPasswordVisible));
  }

  void _onChangeMethod(ChangeLoginMethod event, Emitter<LoginState> emit) {
    emit(
      state.copyWith(
        method: event.method,
        step: AuthFormStep.details,
        code: '',
        status: AuthFormStatus.initial,
        clearFailure: true,
      ),
    );
  }

  Future<void> _onSubmit(SubmitLogin event, Emitter<LoginState> emit) async {
    if (state.isSubmitting) {
      return;
    }
    if (state.step == AuthFormStep.code) {
      await _verifyCode(emit);
    } else if (state.method == LoginMethod.code) {
      await _requestCode(emit);
    } else {
      await _logInWithPassword(emit);
    }
  }

  Future<void> _onChangeCode(
    ChangeLoginCode event,
    Emitter<LoginState> emit,
  ) async {
    final code = AuthValidator.normalizeCode(event.code);
    emit(state.copyWith(code: code, clearFailure: true));
    if (code.length == AuthValidator.codeLength && !state.isSubmitting) {
      await _verifyCode(emit);
    }
  }

  Future<void> _onResend(
    ResendLoginCode event,
    Emitter<LoginState> emit,
  ) async {
    if (state.resendSecondsLeft > 0 || state.isSubmitting) {
      return;
    }
    emit(state.copyWith(clearFailure: true));
    final result = await _requestLoginCodeUseCase(state.email);
    switch (result) {
      case Success():
        add(const StartLoginResendCountdown());
      case Failed(:final failure):
        emit(state.copyWith(failure: failure));
    }
  }

  void _onReturnToDetails(
    ReturnToLoginDetails event,
    Emitter<LoginState> emit,
  ) {
    emit(
      state.copyWith(
        step: AuthFormStep.details,
        code: '',
        status: AuthFormStatus.initial,
        clearFailure: true,
      ),
    );
  }

  Future<void> _onStartCountdown(
    StartLoginResendCountdown event,
    Emitter<LoginState> emit,
  ) {
    const total = AppDurations.resendCodeSeconds;
    emit(state.copyWith(resendSecondsLeft: total));
    return emit.forEach(
      Stream<int>.periodic(
        AppDurations.tick,
        (count) => total - count - 1,
      ).take(total),
      onData: (secondsLeft) => state.copyWith(resendSecondsLeft: secondsLeft),
    );
  }

  Future<void> _logInWithPassword(Emitter<LoginState> emit) async {
    emit(state.copyWith(status: AuthFormStatus.submitting, clearFailure: true));
    final result = await _logInWithPasswordUseCase(
      email: state.email,
      password: state.password,
    );
    if (result case Failed(:final failure)) {
      emit(
        state.copyWith(
          status: AuthFormStatus.failure,
          hasPasswordFailed: true,
          failure: failure,
        ),
      );
      return;
    }
    await _finishIntro();
  }

  /// An existing account keeps its own budgets, and does not need the intro
  /// after signing out.
  Future<void> _finishIntro() async {
    await _markIntroSeenUseCase();
    await _clearStarterAmountUseCase();
  }

  Future<void> _requestCode(Emitter<LoginState> emit) async {
    emit(state.copyWith(status: AuthFormStatus.submitting, clearFailure: true));
    final result = await _requestLoginCodeUseCase(state.email);
    switch (result) {
      case Success():
        emit(
          state.copyWith(
            status: AuthFormStatus.initial,
            step: AuthFormStep.code,
            code: '',
          ),
        );
        add(const StartLoginResendCountdown());
      case Failed(:final failure):
        emit(state.copyWith(status: AuthFormStatus.failure, failure: failure));
    }
  }

  Future<void> _verifyCode(Emitter<LoginState> emit) async {
    emit(state.copyWith(status: AuthFormStatus.submitting, clearFailure: true));
    final result = await _verifyLoginCodeUseCase(
      email: state.email,
      code: state.code,
    );
    if (result case Failed(:final failure)) {
      emit(state.copyWith(status: AuthFormStatus.failure, failure: failure));
      return;
    }
    await _finishIntro();
  }
}
