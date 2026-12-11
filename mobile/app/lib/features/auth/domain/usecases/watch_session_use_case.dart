import 'package:flutter_app/features/auth/domain/entities/auth_session.dart';
import 'package:flutter_app/features/auth/domain/repositories/auth_repository.dart';

class WatchSessionUseCase {
  const WatchSessionUseCase(this._repository);

  final AuthRepository _repository;

  Stream<AuthSession> call() => _repository.watchSession();
}
