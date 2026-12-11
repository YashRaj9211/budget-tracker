import 'package:flutter_app/core/error/failures.dart';
import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/auth/domain/entities/signup_details.dart';
import 'package:flutter_app/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_app/features/auth/domain/validators/auth_validator.dart';

class SignUpUseCase {
  const SignUpUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<UserEntity>> call({
    required SignupDetails details,
    required String code,
  }) async {
    final reason =
        AuthValidator.validateSignup(details) ??
        AuthValidator.validateCode(code);
    if (reason != null) {
      return Failed(ValidationFailure(reason: reason));
    }
    final phone = details.phone?.trim() ?? '';
    return _repository.signUp(
      details: SignupDetails(
        name: details.name.trim(),
        username: details.username.trim(),
        email: details.email.trim(),
        password: details.password,
        phone: phone.isEmpty ? null : phone,
      ),
      code: code,
    );
  }
}
