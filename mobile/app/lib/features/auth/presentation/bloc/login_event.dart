import 'package:equatable/equatable.dart';

import 'package:flutter_app/features/auth/presentation/bloc/auth_form_types.dart';

sealed class LoginEvent extends Equatable {
  const LoginEvent();

  @override
  List<Object?> get props => const [];
}

final class ChangeLoginEmail extends LoginEvent {
  const ChangeLoginEmail(this.email);

  final String email;

  @override
  List<Object?> get props => [email];
}

final class ChangeLoginPassword extends LoginEvent {
  const ChangeLoginPassword(this.password);

  final String password;

  @override
  List<Object?> get props => [password];
}

final class ToggleLoginPasswordVisibility extends LoginEvent {
  const ToggleLoginPasswordVisibility();
}

final class ChangeLoginMethod extends LoginEvent {
  const ChangeLoginMethod(this.method);

  final LoginMethod method;

  @override
  List<Object?> get props => [method];
}

/// Main button: sign in with the password, send a code, or verify the code.
final class SubmitLogin extends LoginEvent {
  const SubmitLogin();
}

/// The code field changed; verifies automatically at 6 digits.
final class ChangeLoginCode extends LoginEvent {
  const ChangeLoginCode(this.code);

  final String code;

  @override
  List<Object?> get props => [code];
}

final class ResendLoginCode extends LoginEvent {
  const ResendLoginCode();
}

/// "Change email" or back from the code step. Keeps the typed email.
final class ReturnToLoginDetails extends LoginEvent {
  const ReturnToLoginDetails();
}

final class StartLoginResendCountdown extends LoginEvent {
  const StartLoginResendCountdown();
}
