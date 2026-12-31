import 'dart:async';

import 'package:flutter_app/core/database/app_database.dart';
import 'package:flutter_app/core/error/failure_mapper.dart';
import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/core/network/live_updates_client.dart';
import 'package:flutter_app/core/network/network_info.dart';
import 'package:flutter_app/core/sync/data_refresher.dart';
import 'package:flutter_app/core/sync/label_sync.dart';
import 'package:flutter_app/core/sync/sync_service.dart';
import 'package:flutter_app/core/utils/app_logger.dart';
import 'package:flutter_app/features/data_sync/domain/entities/data_sync_status.dart';
import 'package:flutter_app/features/data_sync/domain/repositories/data_sync_repository.dart';

class DataSyncRepositoryImpl implements DataSyncRepository {
  DataSyncRepositoryImpl({
    required this._database,
    required this._syncService,
    required this._networkInfo,
    required this._liveUpdates,
    required this._ledgerRefresher,
    required this._budgetRefresher,
    required this._friendsRefresher,
    required this._labelSync,
  });

  final AppDatabase _database;
  final SyncService _syncService;
  final NetworkInfo _networkInfo;
  final LiveUpdatesClient _liveUpdates;
  final DataRefresher _ledgerRefresher;
  final DataRefresher _budgetRefresher;
  final DataRefresher _friendsRefresher;
  final LabelSync _labelSync;

  /// Owner of the data on the phone, so a different account never sees it.
  static const String _ownerKey = 'data_owner';
  static const Duration _debounce = Duration(milliseconds: 500);

  StreamSubscription<LiveEvent>? _liveSubscription;
  StreamSubscription<bool>? _onlineSubscription;
  Timer? _ledgerTimer;
  Timer? _friendsTimer;

  @override
  Future<void> start(String userId) async {
    final owner = await _database.appSettingsDao.readValue(_ownerKey);
    if (owner != null && owner != userId) {
      await _database.clearUserData();
    }
    await _database.appSettingsDao.writeValue(_ownerKey, userId);
    _syncService.start();
    _liveUpdates.start();
    _labelSync.start();
    _liveSubscription ??= _liveUpdates.events.listen(_onLiveEvent);
    // Catch up on what changed while offline.
    _onlineSubscription ??= _networkInfo.onlineChanges
        .skip(1)
        .where((online) => online)
        .listen((_) => unawaited(refreshAll()));
    unawaited(refreshAll());
  }

  @override
  Future<void> waitUntilReady(String userId) => _database.appSettingsDao
      .watchValue(_ownerKey)
      .firstWhere((owner) => owner == userId);

  @override
  Future<void> stop() async {
    _ledgerTimer?.cancel();
    _friendsTimer?.cancel();
    await _liveSubscription?.cancel();
    _liveSubscription = null;
    await _onlineSubscription?.cancel();
    _onlineSubscription = null;
    await _liveUpdates.stop();
    await _labelSync.stop();
    await _syncService.stop();
  }

  @override
  Future<Result<void>> clearUserData() async {
    try {
      await stop();
      await _database.clearUserData();
      await _database.appSettingsDao.deleteValue(_ownerKey);
      return const Success(null);
    } on Object catch (error, stackTrace) {
      AppLogger.error('Clearing user data failed', error, stackTrace);
      return Failed(mapExceptionToFailure(error));
    }
  }

  @override
  Future<Result<void>> refreshAll() async {
    try {
      await Future.wait([
        _ledgerRefresher.refreshFromServer(),
        _budgetRefresher.refreshFromServer(),
        _friendsRefresher.refreshFromServer(),
        _labelSync.refreshFromServer(),
      ]);
      return const Success(null);
    } on Object catch (error, stackTrace) {
      AppLogger.error('Refreshing data failed', error, stackTrace);
      return Failed(mapExceptionToFailure(error));
    }
  }

  @override
  Stream<DataSyncStatus> watchStatus() {
    late final StreamController<DataSyncStatus> controller;
    StreamSubscription<bool>? onlineSub;
    StreamSubscription<int>? countSub;
    bool? online;
    int? count;
    void emit() {
      final isOnline = online;
      final pending = count;
      if (isOnline != null && pending != null) {
        controller.add(
          DataSyncStatus(isOnline: isOnline, pendingCount: pending),
        );
      }
    }

    controller = StreamController<DataSyncStatus>(
      onListen: () async {
        online = await _networkInfo.isOnline;
        emit();
        onlineSub = _networkInfo.onlineChanges.listen((value) {
          online = value;
          emit();
        }, onError: controller.addError);
        countSub = _syncService.watchPendingCount().listen((value) {
          count = value;
          emit();
        }, onError: controller.addError);
      },
      onCancel: () async {
        await onlineSub?.cancel();
        await countSub?.cancel();
        await controller.close();
      },
    );
    return controller.stream.distinct();
  }

  @override
  Stream<LiveNotice> watchNotices() => _liveUpdates.events
      .map(
        (event) => switch (event) {
          LiveEvent.friendRequestReceived => LiveNotice.friendRequestReceived,
          LiveEvent.friendRequestAccepted => LiveNotice.friendRequestAccepted,
          _ => null,
        },
      )
      .where((notice) => notice != null)
      .cast<LiveNotice>();

  void _onLiveEvent(LiveEvent event) {
    switch (event) {
      case LiveEvent.refetchExpenses:
        _ledgerTimer?.cancel();
        _ledgerTimer = Timer(_debounce, () => _refresh(_ledgerRefresher));
      case LiveEvent.friendRequestReceived:
      case LiveEvent.friendRequestAccepted:
      case LiveEvent.friendRequestRejected:
        _friendsTimer?.cancel();
        _friendsTimer = Timer(_debounce, () => _refresh(_friendsRefresher));
    }
  }

  void _refresh(DataRefresher refresher) {
    unawaited(
      refresher.refreshFromServer().catchError((Object error) {
        AppLogger.error('Live refresh failed', error, null);
      }),
    );
  }
}
