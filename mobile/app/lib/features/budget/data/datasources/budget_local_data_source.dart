import 'package:drift/drift.dart';

import 'package:flutter_app/core/database/app_database.dart';
import 'package:flutter_app/core/database/daos/budgets_dao.dart';
import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/entities/budget_entity.dart';
import 'package:flutter_app/core/domain/entities/sync_state.dart';
import 'package:flutter_app/core/sync/sync_operation.dart';
import 'package:flutter_app/features/budget/data/models/budget_model.dart';

abstract interface class BudgetLocalDataSource {
  Stream<List<BudgetEntity>> watchBudgets();

  Future<T> transaction<T>(Future<T> Function() action);

  Future<BudgetRow?> findBudget(String id);

  Future<void> putBudget(BudgetModel budget, SyncState state);

  Future<void> setState(
    String id,
    SyncState state, {
    String? error,
    bool? isDeleted,
  });

  Future<void> deleteBudget(String id);

  Future<void> replaceFromServer(List<BudgetModel> budgets);

  Future<void> enqueue(SyncOperation operation, String budgetId);

  Future<void> removeQueuedFor(String budgetId);
}

class BudgetLocalDataSourceImpl implements BudgetLocalDataSource {
  const BudgetLocalDataSourceImpl(this._db);

  final AppDatabase _db;

  BudgetsDao get _dao => _db.budgetsDao;

  @override
  Stream<List<BudgetEntity>> watchBudgets() => _dao.watchAll().map(
    (rows) => List.unmodifiable(
      rows.map(
        (row) => BudgetEntity(
          id: row.id,
          amountMinor: row.amountMinor,
          currency: row.currencyCode,
          startDate: CalendarDate.fromUtc(row.startDate),
          endDate: CalendarDate.fromUtc(row.endDate),
          alertThreshold: row.alertThreshold,
          syncState: SyncState.fromString(row.syncStatus),
          syncError: row.syncError,
        ),
      ),
    ),
  );

  @override
  Future<T> transaction<T>(Future<T> Function() action) =>
      _db.transaction(action);

  @override
  Future<BudgetRow?> findBudget(String id) => _dao.findById(id);

  @override
  Future<void> putBudget(BudgetModel budget, SyncState state) =>
      _dao.put(budget.toCompanion(syncStatus: state.value));

  @override
  Future<void> setState(
    String id,
    SyncState state, {
    String? error,
    bool? isDeleted,
  }) => _dao.updateRow(
    id,
    BudgetsCompanion(
      syncStatus: Value(state.value),
      syncError: Value(error),
      isDeleted: Value.absentIfNull(isDeleted),
    ),
  );

  @override
  Future<void> deleteBudget(String id) => _dao.deleteRow(id);

  @override
  Future<void> replaceFromServer(List<BudgetModel> budgets) =>
      _dao.replaceFromServer([
        for (final budget in budgets)
          budget.toCompanion(syncStatus: SyncState.synced.value),
      ]);

  @override
  Future<void> enqueue(SyncOperation operation, String budgetId) =>
      _db.syncQueueDao.enqueue(
        SyncQueueCompanion.insert(
          operation: operation.value,
          entityId: budgetId,
          createdAt: DateTime.now().toUtc(),
        ),
      );

  @override
  Future<void> removeQueuedFor(String budgetId) =>
      _db.syncQueueDao.removeForEntity(budgetId);
}
