import 'package:drift/drift.dart';

import 'package:flutter_app/core/database/app_database.dart';
import 'package:flutter_app/core/database/tables/friends_table.dart';
import 'package:flutter_app/core/database/tables/friendships_table.dart';

part 'friends_dao.g.dart';

@DriftAccessor(tables: [Friends, Friendships])
class FriendsDao extends DatabaseAccessor<AppDatabase> with _$FriendsDaoMixin {
  FriendsDao(super.attachedDatabase);

  static const String _synced = 'synced';

  Stream<List<FriendRow>> watchFriends() =>
      (select(friends)..orderBy([(row) => OrderingTerm.asc(row.name)])).watch();

  Future<List<FriendRow>> allFriends() => select(friends).get();

  Stream<List<FriendshipRow>> watchFriendships() =>
      (select(friendships)
            ..where((row) => row.isDeleted.equals(false))
            ..orderBy([(row) => OrderingTerm.desc(row.createdAt)]))
          .watch();

  Future<FriendshipRow?> findFriendship(String id) => (select(
    friendships,
  )..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<void> putFriendship(FriendshipsCompanion row) =>
      into(friendships).insertOnConflictUpdate(row);

  Future<void> updateFriendship(String id, FriendshipsCompanion changes) =>
      (update(friendships)..where((row) => row.id.equals(id))).write(changes);

  Future<void> deleteFriendship(String id) =>
      (delete(friendships)..where((row) => row.id.equals(id))).go();

  Future<void> putFriend(FriendsCompanion row) =>
      into(friends).insertOnConflictUpdate(row);

  /// Server copy wins, except for requests with unsynced changes.
  Future<void> replaceFromServer({
    required List<FriendsCompanion> friendRows,
    required List<FriendshipsCompanion> friendshipRows,
  }) => transaction(() async {
    await delete(friends).go();
    await batch((batch) => batch.insertAll(friends, friendRows));
    final local = await select(friendships).get();
    final byId = {for (final row in local) row.id: row};
    final seen = <String>{};
    for (final row in friendshipRows) {
      seen.add(row.id.value);
      final existing = byId[row.id.value];
      if (existing != null && existing.syncStatus != _synced) {
        continue;
      }
      await into(friendships).insertOnConflictUpdate(row);
    }
    for (final row in local) {
      if (!seen.contains(row.id) && row.syncStatus == _synced) {
        await deleteFriendship(row.id);
      }
    }
  });
}
