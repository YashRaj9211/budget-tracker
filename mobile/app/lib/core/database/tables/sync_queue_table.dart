import 'package:drift/drift.dart';

/// Pending writes, pushed one at a time in `id` order by `SyncService`.
@DataClassName('SyncQueueRow')
class SyncQueue extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// `SyncOperation.value`.
  TextColumn get operation => text()();

  /// Local ID of the record the write is about.
  TextColumn get entityId => text()();

  TextColumn get payloadJson => text().withDefault(const Constant('{}'))();

  /// `updatedAt` of the record the edit was based on (conflict check).
  DateTimeColumn get baseUpdatedAt => dateTime().nullable()();

  DateTimeColumn get createdAt => dateTime()();

  IntColumn get attemptCount => integer().withDefault(const Constant(0))();

  /// A create was sent but its result never arrived: check for a duplicate
  /// before sending it again.
  BoolColumn get outcomeUnknown =>
      boolean().withDefault(const Constant(false))();

  DateTimeColumn get nextAttemptAt => dateTime().nullable()();

  TextColumn get lastError => text().nullable()();
}
