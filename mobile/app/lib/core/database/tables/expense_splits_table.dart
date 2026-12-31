import 'package:drift/drift.dart';

import 'package:flutter_app/core/database/tables/expenses_table.dart';

@DataClassName('ExpenseSplitRow')
@TableIndex(name: 'splits_expense', columns: {#expenseId})
@TableIndex(name: 'splits_user', columns: {#userId})
class ExpenseSplits extends Table {
  TextColumn get id => text()();

  TextColumn get expenseId =>
      text().references(Expenses, #id, onDelete: KeyAction.cascade)();

  TextColumn get userId => text()();

  TextColumn get userName => text().withDefault(const Constant(''))();

  TextColumn get username => text().withDefault(const Constant(''))();

  IntColumn get amountMinor => integer()();

  /// `SplitType.value`.
  TextColumn get splitType => text()();

  IntColumn get percentageBasisPoints => integer().nullable()();

  BoolColumn get isPaid => boolean()();

  /// Whether this person counts the share in their own budget.
  BoolColumn get includeInBudget =>
      boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
