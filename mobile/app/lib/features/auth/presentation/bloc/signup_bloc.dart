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
import 'package:flutter_app/features/onboarding/domain/usecases/get_starter_amount_use_case.dart';
import 'package:flutter_app/features/onboarding/domain/usecases/mark_intro_seen_use_case.dart';
import 'package:flutter_app/features/onboarding/domain/usecases/save_starter_budget_use_case.dart';

/// Sign-up in two steps: details, then the emailed code. The account is
/// created only when the code is sent with the details, so the details stay
/// in this BLoC between the steps.
class SignupBloc extends Bloc<SignupEvent, SignupState> {
  SignupBloc({
    required this._checkUsernameUseCase,
    required this._requestSignupCodeUseCase,
    required this._signUpUseCase,
    required this._getStarterAmountUseCase,
    required this._saveStarterBudgetUseCase,
    required this._markIntroSeenUseCase,
  }) : super(const SignupState()) {
    on<LoadStarterAmount>(_onLoadStarterAmount);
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
    on<ShowPreviousSignupStep>(_onPrevious);
    on<ReturnToSignupEmail>(_onReturnToEmail);
    on<EditSignupUsername>(_onEditUsername);
    on<StartSignupResendCountdown>(
      _onStartCountdown,
      transformer: restartable(),
    );
  }

  static const int _conflict = 409;
  static const String _emailWord = 'email';

  final CheckUsernameUseCase _checkUsernameUseCase;
  final RequestSignupCodeUseCase _requestSignupCodeUseCase;
  final SignUpUseCase _signUpUseCase;
  final GetStarterAmountUseCase _getStarterAmountUseCase;
  final SaveStarterBudgetUseCase _saveStarterBudgetUseCase;
  final MarkIntroSeenUseCase _markIntroSeenUseCase;

  Future<void> _onLoadStarterAmount(
    LoadStarterAmount event,
    Emitter<SignupState> emit,
  ) async {
    final amountMinor = await _getStarterAmountUseCase();
    emit(state.copyWith(starterAmountMinor: amountMinor));
  }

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
    if (state.step == SignupStep.code) {
      await _signUp(emit);
      return;
    }
    final reason = _missing();
    if (reason != null) {
      emit(
        state.copyWith(
          // A username that needs work gets its own field.
          isUsernameEdited:
              state.step == SignupStep.name &&
                  reason != ValidationReason.nameRequired
              ? true
              : null,
          failure: ValidationFailure(
            reason: reason,
            serverMessage: state.usernameUnavailableReason,
          ),
        ),
      );
      return;
    }
    if (state.step != SignupStep.password) {
      emit(
        state.copyWith(
          step: SignupStep.values[state.step.index + 1],
          clearFailure: true,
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
            step: SignupStep.code,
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

  /// What the current question still needs, or null.
  ValidationReason? _missing() => switch (state.step) {
    SignupStep.name =>
      AuthValidator.validateSignupName(state.details) ??
          (state.usernameCheck == UsernameCheckStatus.unavailable
              ? ValidationReason.usernameUnavailable
              : null),
    SignupStep.email => AuthValidator.validateEmail(state.email),
    SignupStep.password => AuthValidator.validateNewPassword(state.password),
    SignupStep.code => null,
  };

  void _onPrevious(ShowPreviousSignupStep event, Emitter<SignupState> emit) {
    if (state.step != SignupStep.name) {
      _showStep(SignupStep.values[state.step.index - 1], emit);
    }
  }

  void _onReturnToEmail(ReturnToSignupEmail event, Emitter<SignupState> emit) =>
      _showStep(SignupStep.email, emit);

  void _showStep(SignupStep step, Emitter<SignupState> emit) {
    emit(
      state.copyWith(
        step: step,
        code: '',
        status: AuthFormStatus.initial,
        clearFailure: true,
      ),
    );
  }

  void _onEditUsername(EditSignupUsername event, Emitter<SignupState> emit) {
    emit(state.copyWith(isUsernameEdited: true));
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
    switch (result) {
      case Success(:final value):
        // The session is saved, so the router is already leaving this page.
        // This finishes on its own; the budget appears on Home when saved.
        await _markIntroSeenUseCase();
        await _saveStarterBudgetUseCase(value.id);
      case Failed(:final failure):
        _emitFailure(failure, emit);
    }
  }

  /// Goes back to the question the server did not accept: a 409 is about the
  /// username; the other one it names is the email.
  void _emitFailure(Failure failure, Emitter<SignupState> emit) {
    if (failure is ValidationFailure && failure.statusCode == _conflict) {
      emit(
        state.copyWith(
          status: AuthFormStatus.failure,
          step: SignupStep.name,
          isUsernameEdited: true,
          code: '',
          usernameCheck: UsernameCheckStatus.unavailable,
          usernameUnavailableReason: failure.serverMessage,
          usernameFocusRequest: state.usernameFocusRequest + 1,
          failure: failure,
        ),
      );
      return;
    }
    final isAboutEmail =
        failure is ValidationFailure &&
        state.step == SignupStep.password &&
        (failure.serverMessage?.toLowerCase().contains(_emailWord) ?? false);
    emit(
      state.copyWith(
        status: AuthFormStatus.failure,
        step: isAboutEmail ? SignupStep.email : null,
        // A wrong code is typed again from the start.
        code: '',
        failure: failure,
      ),
    );
  }
}
