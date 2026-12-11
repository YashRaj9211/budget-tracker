import 'package:flutter_app/features/auth/domain/entities/auth_session.dart';
import 'package:flutter_app/features/auth/domain/repositories/auth_repository.dart';

/// Reads the saved session at start-up. A saved token opens Home at once,
/// even offline; the first 401 triggers a refresh.
class GetCurrentSessionUseCase {
  const GetCurrentSessionUseCase(this._repository);

  final AuthRepository _repository;

  Future<AuthSession> call() => _repository.currentSession();
}
