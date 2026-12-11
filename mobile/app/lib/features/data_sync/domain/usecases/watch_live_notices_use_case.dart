import 'package:flutter_app/features/data_sync/domain/entities/data_sync_status.dart';
import 'package:flutter_app/features/data_sync/domain/repositories/data_sync_repository.dart';

class WatchLiveNoticesUseCase {
  const WatchLiveNoticesUseCase(this._repository);

  final DataSyncRepository _repository;

  Stream<LiveNotice> call() => _repository.watchNotices();
}
