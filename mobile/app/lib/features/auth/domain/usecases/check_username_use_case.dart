import 'package:flutter_app/core/error/failures.dart';
import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/auth/domain/entities/username_availability.dart';
import 'package:flutter_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_app/features/auth/domain/validators/auth_validator.dart';

/// Asks the server only for names that pass the format rule.
class CheckUsernameUseCase {
  const CheckUsernameUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<UsernameAvailability>> call(String username) async {
    if (!AuthValidator.isValidUsername(username)) {
      return const Failed(
        ValidationFailure(reason: ValidationReason.usernameInvalid),
      );
    }
    return _repository.checkUsername(username);
  }
}
