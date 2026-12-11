import 'package:flutter_app/core/error/failures.dart';
import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/auth/domain/entities/signup_details.dart';
import 'package:flutter_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_app/features/auth/domain/validators/auth_validator.dart';

/// Validates the whole form, then asks the server to email a sign-up code.
class RequestSignupCodeUseCase {
  const RequestSignupCodeUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<void>> call(SignupDetails details) async {
    final reason = AuthValidator.validateSignup(details);
    if (reason != null) {
      return Failed(ValidationFailure(reason: reason));
    }
    return _repository.requestSignupCode(
      email: details.email.trim(),
      username: details.username.trim(),
    );
  }
}
