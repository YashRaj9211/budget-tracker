import 'package:flutter_app/features/data_sync/domain/repositories/data_sync_repository.dart';

class StartDataSyncUseCase {
  const StartDataSyncUseCase(this._repository);

  final DataSyncRepository _repository;

  Future<void> call(String userId) => _repository.start(userId);
}
