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

  /// Percent of the limit that triggers the alert. The server accepts it but
  /// does not return it, so a refresh resets it to the default (as on web).
  /// Drift copies this default into generated code without imports, so it
  /// must be a literal; keep it equal to BudgetEntity.defaultAlertThreshold.
  IntColumn get alertThreshold => integer().withDefault(const Constant(80))();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
