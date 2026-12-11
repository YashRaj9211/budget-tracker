import 'package:flutter_app/core/error/failures.dart';
import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_app/features/auth/domain/validators/auth_validator.dart';

class VerifyLoginCodeUseCase {
  const VerifyLoginCodeUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<UserEntity>> call({
    required String email,
    required String code,
  }) async {
    final reason = AuthValidator.validateCode(code);
    if (reason != null) {
      return Failed(ValidationFailure(reason: reason));
    }
    return _repository.verifyLoginCode(email: email.trim(), code: code);
  }
}
