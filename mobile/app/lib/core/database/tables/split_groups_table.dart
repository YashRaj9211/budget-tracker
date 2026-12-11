import 'package:drift/drift.dart';

import 'package:flutter_app/core/database/tables/sync_columns.dart';

/// Groups from `/split/overview`. Same local/server ID scheme as expenses.
@DataClassName('SplitGroupRow')
class SplitGroups extends Table with SyncColumns {
  TextColumn get id => text()();

  TextColumn get serverId => text().nullable().unique()();

  TextColumn get name => text()();

  TextColumn get description => text().nullable()();

  BoolColumn get simplifyDebts => boolean()();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
