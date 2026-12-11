import 'package:flutter_app/core/error/failures.dart';
import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_app/features/auth/domain/validators/auth_validator.dart';

class RequestLoginCodeUseCase {
  const RequestLoginCodeUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<void>> call(String email) async {
    final reason = AuthValidator.validateEmail(email);
    if (reason != null) {
      return Failed(ValidationFailure(reason: reason));
    }
    return _repository.requestLoginCode(email.trim());
  }
}
