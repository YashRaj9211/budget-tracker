import 'package:flutter_app/features/data_sync/domain/entities/data_sync_status.dart';
import 'package:flutter_app/features/data_sync/domain/repositories/data_sync_repository.dart';

class WatchDataSyncStatusUseCase {
  const WatchDataSyncStatusUseCase(this._repository);

  final DataSyncRepository _repository;

  Stream<DataSyncStatus> call() => _repository.watchStatus();
}
