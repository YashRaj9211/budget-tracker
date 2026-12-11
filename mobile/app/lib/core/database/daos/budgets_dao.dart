import 'package:drift/drift.dart';

import 'package:flutter_app/core/database/app_database.dart';
import 'package:flutter_app/core/database/tables/budgets_table.dart';

part 'budgets_dao.g.dart';

@DriftAccessor(tables: [Budgets])
class BudgetsDao extends DatabaseAccessor<AppDatabase> with _$BudgetsDaoMixin {
  BudgetsDao(super.attachedDatabase);

  static const String _synced = 'synced';

  /// Newest start first, like the server.
  Stream<List<BudgetRow>> watchAll() =>
      (select(budgets)
            ..where((row) => row.isDeleted.equals(false))
            ..orderBy([(row) => OrderingTerm.desc(row.startDate)]))
          .watch();

  Future<BudgetRow?> findById(String id) =>
      (select(budgets)..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<void> put(BudgetsCompanion row) =>
      into(budgets).insertOnConflictUpdate(row);

  Future<void> updateRow(String id, BudgetsCompanion changes) =>
      (update(budgets)..where((row) => row.id.equals(id))).write(changes);

  Future<void> deleteRow(String id) =>
      (delete(budgets)..where((row) => row.id.equals(id))).go();

  /// Server copy wins for rows without unsynced changes.
  Future<void> replaceFromServer(List<BudgetsCompanion> rows) =>
      transaction(() async {
        final local = await select(budgets).get();
        final byId = {for (final row in local) row.id: row};
        final seen = <String>{};
        for (final row in rows) {
          seen.add(row.id.value);
          final existing = byId[row.id.value];
          if (existing != null && existing.syncStatus != _synced) {
            continue;
          }
          await into(budgets).insertOnConflictUpdate(row);
        }
        for (final row in local) {
          if (!seen.contains(row.id) && row.syncStatus == _synced) {
            await deleteRow(row.id);
          }
        }
      });
}
