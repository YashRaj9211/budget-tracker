import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/error/failures.dart';
import 'package:flutter_app/features/auth/domain/entities/signup_details.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_form_types.dart';

final class SignupState extends Equatable {
  const SignupState({
    this.status = AuthFormStatus.initial,
    this.step = SignupStep.name,
    this.name = '',
    this.username = '',
    this.isUsernameEdited = false,
    this.email = '',
    this.password = '',
    this.phone = '',
    this.isPasswordVisible = false,
    this.usernameCheck = UsernameCheckStatus.idle,
    this.usernameUnavailableReason,
    this.code = '',
    this.resendSecondsLeft = 0,
    this.usernameFocusRequest = 0,
    this.starterAmountMinor,
    this.failure,
  });

  final AuthFormStatus status;
  final SignupStep step;
  final String name;
  final String username;

  /// Once the user edits the username, it is no longer suggested from the
  /// name.
  final bool isUsernameEdited;
  final String email;
  final String password;
  final String phone;
  final bool isPasswordVisible;
  final UsernameCheckStatus usernameCheck;
  final String? usernameUnavailableReason;
  final String code;
  final int resendSecondsLeft;

  /// Incremented when the username field should take focus (409 from the
  /// server: the name was taken).
  final int usernameFocusRequest;

  /// Budget from the intro that this account starts with.
  final int? starterAmountMinor;
  final Failure? failure;

  bool get isSubmitting => status == AuthFormStatus.submitting;

  SignupDetails get details => SignupDetails(
    name: name,
    username: username,
    email: email,
    password: password,
    phone: phone,
  );

  SignupState copyWith({
    AuthFormStatus? status,
    SignupStep? step,
    String? name,
    String? username,
    bool? isUsernameEdited,
    String? email,
    String? password,
    String? phone,
    bool? isPasswordVisible,
    UsernameCheckStatus? usernameCheck,
    String? usernameUnavailableReason,
    String? code,
    int? resendSecondsLeft,
    int? usernameFocusRequest,
    int? starterAmountMinor,
    Failure? failure,
    bool clearFailure = false,
  }) {
    final nextCheck = usernameCheck ?? this.usernameCheck;
    return SignupState(
      status: status ?? this.status,
      step: step ?? this.step,
      name: name ?? this.name,
      username: username ?? this.username,
      isUsernameEdited: isUsernameEdited ?? this.isUsernameEdited,
      email: email ?? this.email,
      password: password ?? this.password,
      phone: phone ?? this.phone,
      isPasswordVisible: isPasswordVisible ?? this.isPasswordVisible,
      usernameCheck: nextCheck,
      usernameUnavailableReason: nextCheck == UsernameCheckStatus.unavailable
          ? (usernameUnavailableReason ?? this.usernameUnavailableReason)
          : null,
      code: code ?? this.code,
      resendSecondsLeft: resendSecondsLeft ?? this.resendSecondsLeft,
      usernameFocusRequest: usernameFocusRequest ?? this.usernameFocusRequest,
      starterAmountMinor: starterAmountMinor ?? this.starterAmountMinor,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [
    status,
    step,
    name,
    username,
    isUsernameEdited,
    email,
    password,
    phone,
    isPasswordVisible,
    usernameCheck,
    usernameUnavailableReason,
    code,
    resendSecondsLeft,
    usernameFocusRequest,
    starterAmountMinor,
    failure,
  ];
}
