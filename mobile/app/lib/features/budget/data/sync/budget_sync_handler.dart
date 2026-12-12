import 'package:flutter_app/core/database/app_database.dart';
import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/entities/sync_state.dart';
import 'package:flutter_app/core/error/exceptions.dart';
import 'package:flutter_app/core/sync/sync_handler.dart';
import 'package:flutter_app/core/sync/sync_operation.dart';
import 'package:flutter_app/features/budget/data/datasources/budget_local_data_source.dart';
import 'package:flutter_app/features/budget/data/datasources/budget_remote_data_source.dart';
import 'package:flutter_app/features/budget/data/models/budget_model.dart';

/// Budgets keep their client ID on the server, so both writes are safe to
/// repeat. The queued item carries no payload: the current row is sent.
class BudgetSyncHandler implements SyncHandler {
  BudgetSyncHandler({required this._local, required this._remote});

  final BudgetLocalDataSource _local;
  final BudgetRemoteDataSource _remote;

  @override
  Set<SyncOperation> get operations => const {
    SyncOperation.saveBudget,
    SyncOperation.deleteBudget,
  };

  @override
  Future<void> push(SyncQueueRow item) async {
    final row = await _local.findBudget(item.entityId);
    if (item.operation == SyncOperation.deleteBudget.value) {
      try {
        await _remote.deleteBudget(item.entityId);
      } on NotFoundException {
        // Already gone.
      }
      await _local.deleteBudget(item.entityId);
      return;
    }
    if (row == null) {
      return;
    }
    final saved = await _remote.saveBudget(
      BudgetModel(
        id: row.id,
        amountMinor: row.amountMinor,
        period: row.period,
        startDate: CalendarDate.fromUtc(row.startDate),
        endDate: CalendarDate.fromUtc(row.endDate),
        alertThreshold: row.alertThreshold,
      ),
    );
    await _local.putBudget(saved, SyncState.synced);
  }

  @override
  Future<void> reject(SyncQueueRow item, String? message) async {
    if (await _local.findBudget(item.entityId) == null) {
      return;
    }
    await _local.setState(
      item.entityId,
      SyncState.failed,
      error: message,
      isDeleted: item.operation == SyncOperation.deleteBudget.value
          ? false
          : null,
    );
  }
}
