import 'package:drift/drift.dart';

import 'package:flutter_app/core/database/app_database.dart';
import 'package:flutter_app/core/database/tables/expense_splits_table.dart';
import 'package:flutter_app/core/database/tables/expenses_table.dart';

part 'expenses_dao.g.dart';

/// An expense row with its splits.
final class ExpenseWithSplits {
  const ExpenseWithSplits({required this.expense, required this.splits});

  final ExpenseRow expense;
  final List<ExpenseSplitRow> splits;
}

/// An expense from the server, ready to store.
final class ExpenseRecord {
  const ExpenseRecord({required this.expense, required this.splits});

  /// `id` and `serverId` are both the server ID.
  final ExpensesCompanion expense;
  final List<ExpenseSplitsCompanion> splits;

  String get serverId => expense.serverId.value ?? expense.id.value;
}

@DriftAccessor(tables: [Expenses, ExpenseSplits])
class ExpensesDao extends DatabaseAccessor<AppDatabase>
    with _$ExpensesDaoMixin {
  ExpensesDao(super.attachedDatabase);

  static const String _synced = 'synced';

  /// Every expense not waiting to be deleted, with its splits.
  Stream<List<ExpenseWithSplits>> watchAll() {
    final query =
        select(expenses).join([
            leftOuterJoin(
              expenseSplits,
              expenseSplits.expenseId.equalsExp(expenses.id),
            ),
          ])
          ..where(expenses.isDeleted.equals(false))
          ..orderBy([
            OrderingTerm.desc(expenses.expenseDate),
            OrderingTerm.desc(expenses.createdAt),
          ]);
    return query.watch().map(_group);
  }

  List<ExpenseWithSplits> _group(List<TypedResult> rows) {
    final order = <String>[];
    final byId = <String, ExpenseRow>{};
    final splits = <String, List<ExpenseSplitRow>>{};
    for (final row in rows) {
      final expense = row.readTable(expenses);
      if (!byId.containsKey(expense.id)) {
        order.add(expense.id);
        byId[expense.id] = expense;
        splits[expense.id] = <ExpenseSplitRow>[];
      }
      final split = row.readTableOrNull(expenseSplits);
      if (split != null) {
        splits[expense.id]?.add(split);
      }
    }
    return [
      for (final id in order)
        if (byId[id] case final expense?)
          ExpenseWithSplits(
            expense: expense,
            splits: List.unmodifiable(splits[id] ?? const <ExpenseSplitRow>[]),
          ),
    ];
  }

  Future<ExpenseRow?> findById(String id) =>
      (select(expenses)..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<ExpenseRow?> findByServerId(String serverId) => (select(
    expenses,
  )..where((row) => row.serverId.equals(serverId))).getSingleOrNull();

  Future<List<ExpenseSplitRow>> splitsOf(String expenseId) => (select(
    expenseSplits,
  )..where((row) => row.expenseId.equals(expenseId))).get();

  /// Every server ID already linked to a local row.
  Future<Set<String>> linkedServerIds() async {
    final query = selectOnly(expenses)
      ..addColumns([expenses.serverId])
      ..where(expenses.serverId.isNotNull());
    final rows = await query.get();
    return {for (final row in rows) ?row.read(expenses.serverId)};
  }

  /// Saves a record made or edited on the phone, with its splits.
  Future<void> putLocal(
    ExpensesCompanion expense,
    List<ExpenseSplitsCompanion> splits,
  ) => transaction(() async {
    await into(expenses).insertOnConflictUpdate(expense);
    await (delete(
      expenseSplits,
    )..where((row) => row.expenseId.equals(expense.id.value))).go();
    await batch((batch) => batch.insertAll(expenseSplits, splits));
  });

  Future<void> updateRow(String id, ExpensesCompanion changes) =>
      (update(expenses)..where((row) => row.id.equals(id))).write(changes);

  Future<void> deleteRow(String id) =>
      (delete(expenses)..where((row) => row.id.equals(id))).go();

  Future<void> markSplitPaid(String splitId) =>
      (update(expenseSplits)..where((row) => row.id.equals(splitId))).write(
        const ExpenseSplitsCompanion(isPaid: Value(true)),
      );

  /// Stores the server's copy of [record] on the local row [localId] (or a
  /// new row), marks it synced and replaces its splits.
  Future<void> storeServerCopy(ExpenseRecord record, {String? localId}) =>
      transaction(() => _store(record, localId));

  Future<void> _store(ExpenseRecord record, String? localId) async {
    final id = localId ?? record.serverId;
    await into(expenses).insertOnConflictUpdate(
      record.expense.copyWith(
        id: Value(id),
        serverId: Value(record.serverId),
        syncStatus: const Value(_synced),
        syncError: const Value(null),
        isDeleted: const Value(false),
      ),
    );
    await (delete(
      expenseSplits,
    )..where((row) => row.expenseId.equals(id))).go();
    await batch(
      (batch) => batch.insertAll(expenseSplits, [
        for (final split in record.splits) split.copyWith(expenseId: Value(id)),
      ]),
    );
  }

  /// Makes the cache match the server. Rows with unsynced changes and
  /// phone-made rows not yet on the server are kept as they are.
  ///
  /// [records] is the whole list, or only what changed when [serverIds] names
  /// every expense that still exists. Returns false when a record could not be
  /// stored over an unsynced row, so it has to be asked for again.
  Future<bool> replaceFromServer(
    List<ExpenseRecord> records, {
    Set<String>? serverIds,
  }) => transaction(() async {
    final local = await select(expenses).get();
    final byServerId = {for (final row in local) ?row.serverId: row};
    final seen = <String>{...?serverIds};
    var storedAll = true;
    for (final record in records) {
      seen.add(record.serverId);
      final existing = byServerId[record.serverId];
      if (existing != null && existing.syncStatus != _synced) {
        storedAll = false;
        continue;
      }
      await _store(record, existing?.id);
    }
    for (final row in local) {
      final serverId = row.serverId;
      if (serverId != null &&
          !seen.contains(serverId) &&
          row.syncStatus == _synced) {
        await deleteRow(row.id);
      }
    }
    return storedAll;
  });

  /// Rewrites references to a group whose local ID changed to the server's.
  Future<void> moveGroup(String fromGroupId, String toGroupId) =>
      (update(expenses)..where((row) => row.groupId.equals(fromGroupId))).write(
        ExpensesCompanion(groupId: Value(toGroupId)),
      );

  /// Expenses of a deleted group stay, without a group.
  Future<void> clearGroup(String groupId) =>
      (update(expenses)..where((row) => row.groupId.equals(groupId))).write(
        const ExpensesCompanion(groupId: Value(null)),
      );
}
