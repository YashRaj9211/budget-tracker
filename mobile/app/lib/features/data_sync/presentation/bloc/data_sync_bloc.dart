import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import 'package:flutter_app/features/data_sync/domain/usecases/start_data_sync_use_case.dart';
import 'package:flutter_app/features/data_sync/domain/usecases/stop_data_sync_use_case.dart';
import 'package:flutter_app/features/data_sync/domain/usecases/watch_data_sync_status_use_case.dart';
import 'package:flutter_app/features/data_sync/domain/usecases/watch_live_notices_use_case.dart';
import 'package:flutter_app/features/data_sync/presentation/bloc/data_sync_event.dart';
import 'package:flutter_app/features/data_sync/presentation/bloc/data_sync_state.dart';

/// App-wide: runs sync while signed in and reports online / pending state.
class DataSyncBloc extends Bloc<DataSyncEvent, DataSyncState> {
  DataSyncBloc({
    required this._startDataSyncUseCase,
    required this._stopDataSyncUseCase,
    required this._watchDataSyncStatusUseCase,
    required this._watchLiveNoticesUseCase,
  }) : super(const DataSyncState()) {
    on<StartDataSync>(_onStart, transformer: restartable());
    on<StopDataSync>(_onStop, transformer: droppable());
  }

  final StartDataSyncUseCase _startDataSyncUseCase;
  final StopDataSyncUseCase _stopDataSyncUseCase;
  final WatchDataSyncStatusUseCase _watchDataSyncStatusUseCase;
  final WatchLiveNoticesUseCase _watchLiveNoticesUseCase;

  Future<void> _onStart(
    StartDataSync event,
    Emitter<DataSyncState> emit,
  ) async {
    await _startDataSyncUseCase(event.userId);
    emit(state.copyWith(status: DataSyncStatusKind.active));
    await Future.wait([
      emit.forEach(
        _watchDataSyncStatusUseCase(),
        onData: (status) => state.copyWith(
          isOnline: status.isOnline,
          pendingCount: status.pendingCount,
        ),
      ),
      emit.forEach(
        _watchLiveNoticesUseCase(),
        onData: (notice) =>
            state.copyWith(notice: notice, noticeCount: state.noticeCount + 1),
      ),
    ]);
  }

  Future<void> _onStop(StopDataSync event, Emitter<DataSyncState> emit) async {
    await _stopDataSyncUseCase();
    emit(const DataSyncState());
  }
}
