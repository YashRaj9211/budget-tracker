import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import 'package:flutter_app/core/constants/app_durations.dart';
import 'package:flutter_app/core/error/failures.dart';
import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/auth/domain/usecases/check_username_use_case.dart';
import 'package:flutter_app/features/auth/domain/usecases/request_signup_code_use_case.dart';
import 'package:flutter_app/features/auth/domain/usecases/sign_up_use_case.dart';
import 'package:flutter_app/features/auth/domain/validators/auth_validator.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_form_types.dart';
import 'package:flutter_app/features/auth/presentation/bloc/signup_event.dart';
import 'package:flutter_app/features/auth/presentation/bloc/signup_state.dart';

/// Sign-up in two steps: details, then the emailed code. The account is
/// created only when the code is sent with the details, so the details stay
/// in this BLoC between the steps.
class SignupBloc extends Bloc<SignupEvent, SignupState> {
  SignupBloc({
    required this._checkUsernameUseCase,
    required this._requestSignupCodeUseCase,
    required this._signUpUseCase,
  }) : super(const SignupState()) {
    on<ChangeSignupName>(_onChangeName);
    on<ChangeSignupUsername>(_onChangeUsername);
    on<ChangeSignupEmail>(_onChangeEmail);
    on<ChangeSignupPassword>(_onChangePassword);
    on<ChangeSignupPhone>(_onChangePhone);
    on<ToggleSignupPasswordVisibility>(_onTogglePasswordVisibility);
    on<CheckSignupUsername>(_onCheckUsername, transformer: restartable());
    on<SubmitSignup>(_onSubmit, transformer: droppable());
    on<ChangeSignupCode>(_onChangeCode, transformer: sequential());
    on<ResendSignupCode>(_onResend, transformer: droppable());
    on<ReturnToSignupDetails>(_onReturnToDetails);
    on<StartSignupResendCountdown>(
      _onStartCountdown,
      transformer: restartable(),
    );
  }

  static const int _conflict = 409;

  final CheckUsernameUseCase _checkUsernameUseCase;
  final RequestSignupCodeUseCase _requestSignupCodeUseCase;
  final SignUpUseCase _signUpUseCase;

  void _onChangeName(ChangeSignupName event, Emitter<SignupState> emit) {
    if (state.isUsernameEdited) {
      emit(state.copyWith(name: event.name, clearFailure: true));
      return;
    }
    final suggestion = AuthValidator.suggestUsername(event.name);
    emit(
      state.copyWith(
        name: event.name,
        username: suggestion,
        clearFailure: true,
      ),
    );
    add(CheckSignupUsername(suggestion));
  }

  void _onChangeUsername(
    ChangeSignupUsername event,
    Emitter<SignupState> emit,
  ) {
    final username = AuthValidator.normalizeUsername(event.username);
    emit(
      state.copyWith(
        username: username,
        isUsernameEdited: true,
        clearFailure: true,
      ),
    );
    add(CheckSignupUsername(username));
  }

  void _onChangeEmail(ChangeSignupEmail event, Emitter<SignupState> emit) {
    emit(state.copyWith(email: event.email, clearFailure: true));
  }

  void _onChangePassword(
    ChangeSignupPassword event,
    Emitter<SignupState> emit,
  ) {
    emit(state.copyWith(password: event.password, clearFailure: true));
  }

  void _onChangePhone(ChangeSignupPhone event, Emitter<SignupState> emit) {
    emit(state.copyWith(phone: event.phone));
  }

  void _onTogglePasswordVisibility(
    ToggleSignupPasswordVisibility event,
    Emitter<SignupState> emit,
  ) {
    emit(state.copyWith(isPasswordVisible: !state.isPasswordVisible));
  }

  /// Restartable: a newer username cancels this one, including the wait, so
  /// the wait works as the debounce.
  Future<void> _onCheckUsername(
    CheckSignupUsername event,
    Emitter<SignupState> emit,
  ) async {
    if (event.username.isEmpty) {
      emit(state.copyWith(usernameCheck: UsernameCheckStatus.idle));
      return;
    }
    emit(state.copyWith(usernameCheck: UsernameCheckStatus.checking));
    await Future<void>.delayed(AppDurations.usernameCheckDebounce);
    if (emit.isDone) {
      return;
    }
    final result = await _checkUsernameUseCase(event.username);
    if (emit.isDone) {
      return;
    }
    switch (result) {
      case Success(:final value) when value.isAvailable:
        emit(state.copyWith(usernameCheck: UsernameCheckStatus.available));
      case Success(:final value):
        emit(
          state.copyWith(
            usernameCheck: UsernameCheckStatus.unavailable,
            usernameUnavailableReason: value.reason,
          ),
        );
      case Failed(failure: ValidationFailure(reason: final reason))
          when reason == ValidationReason.usernameInvalid:
        emit(state.copyWith(usernameCheck: UsernameCheckStatus.unavailable));
      case Failed():
        // A failed check never blocks sign-up; the server checks again.
        emit(state.copyWith(usernameCheck: UsernameCheckStatus.idle));
    }
  }

  Future<void> _onSubmit(SubmitSignup event, Emitter<SignupState> emit) async {
    if (state.isSubmitting) {
      return;
    }
    if (state.step == AuthFormStep.code) {
      await _signUp(emit);
      return;
    }
    if (state.usernameCheck == UsernameCheckStatus.unavailable &&
        AuthValidator.isValidUsername(state.username)) {
      emit(
        state.copyWith(
          failure: ValidationFailure(
            reason: ValidationReason.usernameUnavailable,
            serverMessage: state.usernameUnavailableReason,
          ),
        ),
      );
      return;
    }
    emit(state.copyWith(status: AuthFormStatus.submitting, clearFailure: true));
    final result = await _requestSignupCodeUseCase(state.details);
    switch (result) {
      case Success():
        emit(
          state.copyWith(
            status: AuthFormStatus.initial,
            step: AuthFormStep.code,
            code: '',
          ),
        );
        add(const StartSignupResendCountdown());
      case Failed(:final failure):
        _emitFailure(failure, emit);
    }
  }

  Future<void> _onChangeCode(
    ChangeSignupCode event,
    Emitter<SignupState> emit,
  ) async {
    final code = AuthValidator.normalizeCode(event.code);
    emit(state.copyWith(code: code, clearFailure: true));
    if (code.length == AuthValidator.codeLength && !state.isSubmitting) {
      await _signUp(emit);
    }
  }

  Future<void> _onResend(
    ResendSignupCode event,
    Emitter<SignupState> emit,
  ) async {
    if (state.resendSecondsLeft > 0 || state.isSubmitting) {
      return;
    }
    emit(state.copyWith(clearFailure: true));
    final result = await _requestSignupCodeUseCase(state.details);
    switch (result) {
      case Success():
        add(const StartSignupResendCountdown());
      case Failed(:final failure):
        _emitFailure(failure, emit);
    }
  }

  void _onReturnToDetails(
    ReturnToSignupDetails event,
    Emitter<SignupState> emit,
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
    StartSignupResendCountdown event,
    Emitter<SignupState> emit,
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

  Future<void> _signUp(Emitter<SignupState> emit) async {
    emit(state.copyWith(status: AuthFormStatus.submitting, clearFailure: true));
    final result = await _signUpUseCase(
      details: state.details,
      code: state.code,
    );
    if (result case Failed(:final failure)) {
      _emitFailure(failure, emit);
    }
  }

  /// A 409 means the username was taken: go back to that field.
  void _emitFailure(Failure failure, Emitter<SignupState> emit) {
    if (failure is ValidationFailure && failure.statusCode == _conflict) {
      emit(
        state.copyWith(
          status: AuthFormStatus.failure,
          step: AuthFormStep.details,
          code: '',
          usernameCheck: UsernameCheckStatus.unavailable,
          usernameUnavailableReason: failure.serverMessage,
          usernameFocusRequest: state.usernameFocusRequest + 1,
          failure: failure,
        ),
      );
      return;
    }
    emit(state.copyWith(status: AuthFormStatus.failure, failure: failure));
  }
}
