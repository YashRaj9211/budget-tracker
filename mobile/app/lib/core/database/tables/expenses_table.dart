import 'package:drift/drift.dart';

import 'package:flutter_app/core/database/tables/sync_columns.dart';

/// Expenses, income, splits and settlements. Rows made on the phone have
/// `id = local-<uuid>` until synced; [serverId] is then filled in and the
/// local `id` is kept so open screens keep working.
@DataClassName('ExpenseRow')
@TableIndex(name: 'expenses_date', columns: {#expenseDate})
@TableIndex(name: 'expenses_group', columns: {#groupId})
class Expenses extends Table with SyncColumns {
  TextColumn get id => text()();

  TextColumn get serverId => text().nullable().unique()();

  IntColumn get amountMinor => integer()();

  TextColumn get currencyCode => text()();

  TextColumn get description => text()();

  TextColumn get note => text().nullable()();

  /// `ExpenseType.value`.
  TextColumn get type => text()();

  BoolColumn get isSettlement => boolean()();

  BoolColumn get includeInBudget => boolean()();

  /// UTC midnight of the calendar day.
  DateTimeColumn get expenseDate => dateTime()();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  TextColumn get payerUserId => text()();

  TextColumn get payerName => text().withDefault(const Constant(''))();

  TextColumn get payerUsername => text().withDefault(const Constant(''))();

  TextColumn get categoryId => text().nullable()();

  /// Local group ID. No foreign key: expenses outlive deleted groups.
  TextColumn get groupId => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
