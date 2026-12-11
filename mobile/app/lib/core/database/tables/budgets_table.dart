import 'package:drift/drift.dart';

import 'package:flutter_app/core/database/tables/sync_columns.dart';

/// Budgets. The ID is a client UUID that the server keeps.
@DataClassName('BudgetRow')
class Budgets extends Table with SyncColumns {
  TextColumn get id => text()();

  IntColumn get amountMinor => integer()();

  TextColumn get currencyCode => text()();

  TextColumn get period => text().withDefault(const Constant('MONTHLY'))();

  DateTimeColumn get startDate => dateTime()();

  DateTimeColumn get endDate => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
