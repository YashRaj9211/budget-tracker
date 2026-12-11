import 'package:drift/drift.dart';

/// Columns every synced table shares. `syncStatus` holds `SyncState.value`.
mixin SyncColumns on Table {
  TextColumn get syncStatus => text().withDefault(const Constant('synced'))();

  /// Server message when the last push was rejected.
  TextColumn get syncError => text().nullable()();

  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
}
