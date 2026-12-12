import 'dart:async';

import 'package:uuid/uuid.dart';

import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/entities/budget_entity.dart';
import 'package:flutter_app/core/domain/entities/sync_state.dart';
import 'package:flutter_app/core/error/failure_mapper.dart';
import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/core/sync/data_refresher.dart';
import 'package:flutter_app/core/sync/sync_lock.dart';
import 'package:flutter_app/core/sync/sync_operation.dart';
import 'package:flutter_app/core/sync/sync_service.dart';
import 'package:flutter_app/core/utils/app_logger.dart';
import 'package:flutter_app/features/budget/data/datasources/budget_local_data_source.dart';
import 'package:flutter_app/features/budget/data/datasources/budget_remote_data_source.dart';
import 'package:flutter_app/features/budget/data/models/budget_model.dart';
import 'package:flutter_app/features/budget/domain/repositories/budget_repository.dart';

class BudgetRepositoryImpl implements BudgetRepository, DataRefresher {
  BudgetRepositoryImpl({
    required this._local,
    required this._remote,
    required this._syncService,
    required this._lock,
    this._uuid = const Uuid(),
  });

  final BudgetLocalDataSource _local;
  final BudgetRemoteDataSource _remote;
  final SyncService _syncService;
  final SyncLock _lock;
  final Uuid _uuid;

  @override
  Stream<List<BudgetEntity>> watchBudgets() => _local.watchBudgets();

  @override
  Future<Result<void>> refresh() => _guard(refreshFromServer);

  @override
  Future<void> refreshFromServer() async {
    await _syncService.requestSync();
    await _lock.run(() async {
      await _local.replaceFromServer(await _remote.fetchBudgets());
    });
  }

  @override
  Future<Result<void>> saveBudget({
    required int amountMinor,
    required CalendarDate startDate,
    required CalendarDate endDate,
    required int alertThreshold,
    String? id,
  }) => _write(() async {
    final budget = BudgetModel(
      id: id ?? _uuid.v4(),
      amountMinor: amountMinor,
      period: BudgetModel.monthly,
      startDate: startDate,
      endDate: endDate,
      alertThreshold: alertThreshold,
    );
    await _local.transaction(() async {
      final existing = await _local.findBudget(budget.id);
      await _local.removeQueuedFor(budget.id);
      await _local.putBudget(
        budget,
        existing == null ? SyncState.pendingCreate : SyncState.pendingUpdate,
      );
      await _local.enqueue(SyncOperation.saveBudget, budget.id);
    });
  });

  @override
  Future<Result<void>> deleteBudget(String id) => _write(() async {
    await _local.transaction(() async {
      await _local.removeQueuedFor(id);
      await _local.setState(id, SyncState.pendingDelete, isDeleted: true);
      await _local.enqueue(SyncOperation.deleteBudget, id);
    });
  });

  @override
  Future<Result<void>> discardChange(String id) => _guard(() async {
    final server = await _remote.fetchBudgets();
    await _lock.run(() async {
      await _local.removeQueuedFor(id);
      final copy = server.where((budget) => budget.id == id);
      if (copy.isEmpty) {
        await _local.deleteBudget(id);
      } else {
        await _local.putBudget(copy.first, SyncState.synced);
      }
    });
  });

  Future<Result<void>> _write(Future<void> Function() action) async {
    final result = await _guard(action);
    if (result is Success<void>) {
      unawaited(_syncService.requestSync());
    }
    return result;
  }

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } on Object catch (error, stackTrace) {
      AppLogger.error('Budget operation failed', error, stackTrace);
      return Failed(mapExceptionToFailure(error));
    }
  }
}
