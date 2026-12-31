import 'package:flutter_app/core/error/failures.dart';
import 'package:flutter_app/features/auth/domain/entities/signup_details.dart';

/// Auth input rules, matching the server (`docs/reference/03-api.md`).
abstract final class AuthValidator {
  static const int minPasswordLength = 6;
  static const int codeLength = 6;
  static const int maxUsernameLength = 20;

  static final RegExp _usernamePattern = RegExp(r'^[a-z0-9_]{3,20}$');
  static final RegExp _emailPattern = RegExp(r'^\S+@\S+\.\S+$');
  static final RegExp _notUsernameChar = RegExp('[^a-z0-9_]');
  static final RegExp _notSuggestionChar = RegExp('[^a-z0-9]');
  static final RegExp _notDigit = RegExp(r'\D');

  /// Lowercases and drops characters a username cannot contain, as the web
  /// form does while typing.
  static String normalizeUsername(String input) =>
      input.toLowerCase().replaceAll(_notUsernameChar, '');

  /// Username suggested from the full name (lowercase letters and digits).
  static String suggestUsername(String name) {
    final suggestion = name.toLowerCase().replaceAll(_notSuggestionChar, '');
    return suggestion.length > maxUsernameLength
        ? suggestion.substring(0, maxUsernameLength)
        : suggestion;
  }

  /// Keeps digits only, at most [codeLength].
  static String normalizeCode(String input) {
    final digits = input.replaceAll(_notDigit, '');
    return digits.length > codeLength
        ? digits.substring(0, codeLength)
        : digits;
  }

  static bool isValidUsername(String username) =>
      _usernamePattern.hasMatch(username);

  static ValidationReason? validateLogin({
    required String email,
    required String password,
  }) {
    if (email.trim().isEmpty) {
      return ValidationReason.emailRequired;
    }
    if (password.isEmpty) {
      return ValidationReason.passwordRequired;
    }
    return null;
  }

  static ValidationReason? validateEmail(String email) {
    final trimmed = email.trim();
    if (trimmed.isEmpty) {
      return ValidationReason.emailRequired;
    }
    return _emailPattern.hasMatch(trimmed)
        ? null
        : ValidationReason.emailInvalid;
  }

  static ValidationReason? validateNewPassword(String password) =>
      password.length < minPasswordLength
      ? ValidationReason.passwordTooShort
      : null;

  static ValidationReason? validateCode(String code) =>
      code.length == codeLength ? null : ValidationReason.codeIncomplete;

  static ValidationReason? validateSignup(SignupDetails details) =>
      validateSignupName(details) ??
      validateEmail(details.email) ??
      validateNewPassword(details.password);

  /// Name and username.
  static ValidationReason? validateSignupName(SignupDetails details) {
    if (details.name.trim().isEmpty) {
      return ValidationReason.nameRequired;
    }
    final username = details.username.trim();
    if (username.isEmpty) {
      return ValidationReason.usernameRequired;
    }
    if (!isValidUsername(username)) {
      return ValidationReason.usernameInvalid;
    }
    return null;
  }
}
