import 'package:drift/drift.dart';

import 'package:flutter_app/core/database/app_database.dart';
import 'package:flutter_app/core/database/tables/group_members_table.dart';
import 'package:flutter_app/core/database/tables/split_groups_table.dart';

part 'groups_dao.g.dart';

final class GroupWithMembers {
  const GroupWithMembers({required this.group, required this.members});

  final SplitGroupRow group;
  final List<GroupMemberRow> members;
}

/// A group from the server, ready to store.
final class GroupRecord {
  const GroupRecord({required this.group, required this.members});

  /// `id` and `serverId` are both the server ID.
  final SplitGroupsCompanion group;
  final List<GroupMembersCompanion> members;

  String get serverId => group.serverId.value ?? group.id.value;
}

@DriftAccessor(tables: [SplitGroups, GroupMembers])
class GroupsDao extends DatabaseAccessor<AppDatabase> with _$GroupsDaoMixin {
  GroupsDao(super.attachedDatabase);

  static const String _synced = 'synced';

  Stream<List<GroupWithMembers>> watchAll() {
    final query =
        select(splitGroups).join([
            leftOuterJoin(
              groupMembers,
              groupMembers.groupId.equalsExp(splitGroups.id),
            ),
          ])
          ..where(splitGroups.isDeleted.equals(false))
          ..orderBy([
            OrderingTerm.desc(splitGroups.createdAt),
            OrderingTerm.asc(groupMembers.joinedAt),
          ]);
    return query.watch().map((rows) {
      final order = <String>[];
      final groups = <String, SplitGroupRow>{};
      final members = <String, List<GroupMemberRow>>{};
      for (final row in rows) {
        final group = row.readTable(splitGroups);
        if (!groups.containsKey(group.id)) {
          order.add(group.id);
          groups[group.id] = group;
          members[group.id] = <GroupMemberRow>[];
        }
        final member = row.readTableOrNull(groupMembers);
        if (member != null) {
          members[group.id]?.add(member);
        }
      }
      return [
        for (final id in order)
          if (groups[id] case final group?)
            GroupWithMembers(
              group: group,
              members: List.unmodifiable(members[id] ?? const []),
            ),
      ];
    });
  }

  Future<SplitGroupRow?> findById(String id) => (select(
    splitGroups,
  )..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<SplitGroupRow?> findByServerId(String serverId) => (select(
    splitGroups,
  )..where((row) => row.serverId.equals(serverId))).getSingleOrNull();

  Future<List<GroupMemberRow>> membersOf(String groupId) =>
      (select(groupMembers)..where((row) => row.groupId.equals(groupId))).get();

  Future<Set<String>> linkedServerIds() async {
    final query = selectOnly(splitGroups)
      ..addColumns([splitGroups.serverId])
      ..where(splitGroups.serverId.isNotNull());
    final rows = await query.get();
    return {for (final row in rows) ?row.read(splitGroups.serverId)};
  }

  Future<void> putLocal(
    SplitGroupsCompanion group,
    List<GroupMembersCompanion> members,
  ) => transaction(() async {
    await into(splitGroups).insertOnConflictUpdate(group);
    await batch(
      (batch) => batch.insertAllOnConflictUpdate(groupMembers, members),
    );
  });

  Future<void> putMember(GroupMembersCompanion member) =>
      into(groupMembers).insertOnConflictUpdate(member);

  Future<void> deleteMember(String groupId, String userId) =>
      (delete(groupMembers)..where(
            (row) => row.groupId.equals(groupId) & row.userId.equals(userId),
          ))
          .go();

  Future<void> updateGroup(String id, SplitGroupsCompanion changes) =>
      (update(splitGroups)..where((row) => row.id.equals(id))).write(changes);

  Future<void> deleteGroup(String id) =>
      (delete(splitGroups)..where((row) => row.id.equals(id))).go();

  Future<void> storeServerCopy(GroupRecord record, {String? localId}) =>
      transaction(() => _store(record, localId));

  Future<void> _store(GroupRecord record, String? localId) async {
    final id = localId ?? record.serverId;
    await into(splitGroups).insertOnConflictUpdate(
      record.group.copyWith(
        id: Value(id),
        serverId: Value(record.serverId),
        syncStatus: const Value(_synced),
        syncError: const Value(null),
        isDeleted: const Value(false),
      ),
    );
    await (delete(
          groupMembers,
        )..where((row) => row.groupId.equals(id) & row.isPending.equals(false)))
        .go();
    await batch(
      (batch) => batch.insertAllOnConflictUpdate(groupMembers, [
        for (final member in record.members)
          member.copyWith(groupId: Value(id), isPending: const Value(false)),
      ]),
    );
  }

  /// Makes the cache match the server, keeping rows with unsynced changes.
  Future<void> replaceFromServer(List<GroupRecord> records) =>
      transaction(() async {
        final local = await select(splitGroups).get();
        final byServerId = {for (final row in local) ?row.serverId: row};
        final seen = <String>{};
        for (final record in records) {
          seen.add(record.serverId);
          final existing = byServerId[record.serverId];
          if (existing != null && existing.syncStatus != _synced) {
            continue;
          }
          await _store(record, existing?.id);
        }
        for (final row in local) {
          final serverId = row.serverId;
          if (serverId != null &&
              !seen.contains(serverId) &&
              row.syncStatus == _synced) {
            await deleteGroup(row.id);
          }
        }
      });
}
