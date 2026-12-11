import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/error/failures.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_form_types.dart';

final class LoginState extends Equatable {
  const LoginState({
    this.status = AuthFormStatus.initial,
    this.method = LoginMethod.password,
    this.step = AuthFormStep.details,
    this.email = '',
    this.password = '',
    this.isPasswordVisible = false,
    this.hasPasswordFailed = false,
    this.code = '',
    this.resendSecondsLeft = 0,
    this.failure,
  });

  final AuthFormStatus status;
  final LoginMethod method;
  final AuthFormStep step;
  final String email;
  final String password;
  final bool isPasswordVisible;

  /// After a failed password sign-in, the code option is shown more clearly:
  /// there is no password reset, so a code is how someone gets back in.
  final bool hasPasswordFailed;
  final String code;
  final int resendSecondsLeft;
  final Failure? failure;

  bool get isSubmitting => status == AuthFormStatus.submitting;

  LoginState copyWith({
    AuthFormStatus? status,
    LoginMethod? method,
    AuthFormStep? step,
    String? email,
    String? password,
    bool? isPasswordVisible,
    bool? hasPasswordFailed,
    String? code,
    int? resendSecondsLeft,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return LoginState(
      status: status ?? this.status,
      method: method ?? this.method,
      step: step ?? this.step,
      email: email ?? this.email,
      password: password ?? this.password,
      isPasswordVisible: isPasswordVisible ?? this.isPasswordVisible,
      hasPasswordFailed: hasPasswordFailed ?? this.hasPasswordFailed,
      code: code ?? this.code,
      resendSecondsLeft: resendSecondsLeft ?? this.resendSecondsLeft,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [
    status,
    method,
    step,
    email,
    password,
    isPasswordVisible,
    hasPasswordFailed,
    code,
    resendSecondsLeft,
    failure,
  ];
}
