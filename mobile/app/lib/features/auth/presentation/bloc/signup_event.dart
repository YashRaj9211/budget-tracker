import 'package:equatable/equatable.dart';

sealed class SignupEvent extends Equatable {
  const SignupEvent();

  @override
  List<Object?> get props => const [];
}

/// Reads the budget picked in the intro, to mention it on this page.
final class LoadStarterAmount extends SignupEvent {
  const LoadStarterAmount();
}

/// Also suggests a username until the user edits that field.
final class ChangeSignupName extends SignupEvent {
  const ChangeSignupName(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}

final class ChangeSignupUsername extends SignupEvent {
  const ChangeSignupUsername(this.username);

  final String username;

  @override
  List<Object?> get props => [username];
}

final class ChangeSignupEmail extends SignupEvent {
  const ChangeSignupEmail(this.email);

  final String email;

  @override
  List<Object?> get props => [email];
}

final class ChangeSignupPassword extends SignupEvent {
  const ChangeSignupPassword(this.password);

  final String password;

  @override
  List<Object?> get props => [password];
}

final class ChangeSignupPhone extends SignupEvent {
  const ChangeSignupPhone(this.phone);

  final String phone;

  @override
  List<Object?> get props => [phone];
}

final class ToggleSignupPasswordVisibility extends SignupEvent {
  const ToggleSignupPasswordVisibility();
}

/// Checks the current username after a short pause in typing.
final class CheckSignupUsername extends SignupEvent {
  const CheckSignupUsername(this.username);

  final String username;

  @override
  List<Object?> get props => [username];
}

/// Main button: next question, request the code, or create the account.
final class SubmitSignup extends SignupEvent {
  const SubmitSignup();
}

final class ChangeSignupCode extends SignupEvent {
  const ChangeSignupCode(this.code);

  final String code;

  @override
  List<Object?> get props => [code];
}

final class ResendSignupCode extends SignupEvent {
  const ResendSignupCode();
}

/// Back. Keeps every typed value.
final class ShowPreviousSignupStep extends SignupEvent {
  const ShowPreviousSignupStep();
}

/// "Change" next to the email on the code step.
final class ReturnToSignupEmail extends SignupEvent {
  const ReturnToSignupEmail();
}

/// "Change" next to the suggested username: it gets its own field.
final class EditSignupUsername extends SignupEvent {
  const EditSignupUsername();
}

final class StartSignupResendCountdown extends SignupEvent {
  const StartSignupResendCountdown();
}
