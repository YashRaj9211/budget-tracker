import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_app/features/data_sync/domain/repositories/data_sync_repository.dart';

/// Logging out leaves no data behind: the user's records, queued writes
/// and per-user settings are removed, then the session.
class LogOutUseCase {
  const LogOutUseCase(this._repository, this._dataSyncRepository);

  final AuthRepository _repository;
  final DataSyncRepository _dataSyncRepository;

  Future<Result<void>> call() async {
    await _dataSyncRepository.clearUserData();
    return _repository.logOut();
  }
}
