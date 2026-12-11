import 'package:flutter_app/core/error/failures.dart';
import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_app/features/auth/domain/validators/auth_validator.dart';

class LogInWithPasswordUseCase {
  const LogInWithPasswordUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<UserEntity>> call({
    required String email,
    required String password,
  }) async {
    final reason = AuthValidator.validateLogin(
      email: email,
      password: password,
    );
    if (reason != null) {
      return Failed(ValidationFailure(reason: reason));
    }
    return _repository.logInWithPassword(
      email: email.trim(),
      password: password,
    );
  }
}
