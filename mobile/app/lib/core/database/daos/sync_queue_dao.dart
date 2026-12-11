import 'package:drift/drift.dart';

import 'package:flutter_app/core/database/app_database.dart';
import 'package:flutter_app/core/database/tables/sync_queue_table.dart';

part 'sync_queue_dao.g.dart';

@DriftAccessor(tables: [SyncQueue])
class SyncQueueDao extends DatabaseAccessor<AppDatabase>
    with _$SyncQueueDaoMixin {
  SyncQueueDao(super.attachedDatabase);

  Future<int> enqueue(SyncQueueCompanion item) => into(syncQueue).insert(item);

  /// The oldest pending write.
  Future<SyncQueueRow?> next() =>
      (select(syncQueue)
            ..orderBy([(row) => OrderingTerm.asc(row.id)])
            ..limit(1))
          .getSingleOrNull();

  Stream<int> watchCount() {
    final count = syncQueue.id.count();
    final query = selectOnly(syncQueue)..addColumns([count]);
    return query.watchSingle().map((row) => row.read(count) ?? 0);
  }

  Future<List<SyncQueueRow>> forEntity(String entityId) =>
      (select(syncQueue)..where((row) => row.entityId.equals(entityId))).get();

  Future<void> updateItem(int id, SyncQueueCompanion changes) =>
      (update(syncQueue)..where((row) => row.id.equals(id))).write(changes);

  Future<void> remove(int id) =>
      (delete(syncQueue)..where((row) => row.id.equals(id))).go();

  Future<void> removeForEntity(String entityId) =>
      (delete(syncQueue)..where((row) => row.entityId.equals(entityId))).go();
}
