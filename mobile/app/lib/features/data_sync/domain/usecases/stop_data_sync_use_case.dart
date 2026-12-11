import 'package:flutter_app/features/data_sync/domain/repositories/data_sync_repository.dart';

class StopDataSyncUseCase {
  const StopDataSyncUseCase(this._repository);

  final DataSyncRepository _repository;

  Future<void> call() => _repository.stop();
}
