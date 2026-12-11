import 'package:drift/drift.dart';

import 'package:flutter_app/core/database/tables/split_groups_table.dart';

@DataClassName('GroupMemberRow')
class GroupMembers extends Table {
  TextColumn get groupId =>
      text().references(SplitGroups, #id, onDelete: KeyAction.cascade)();

  TextColumn get userId => text()();

  /// `GroupRole.value`.
  TextColumn get role => text()();

  DateTimeColumn get joinedAt => dateTime()();

  TextColumn get userName => text().withDefault(const Constant(''))();

  TextColumn get username => text().withDefault(const Constant(''))();

  /// True for a member added on the phone and not yet synced.
  BoolColumn get isPending => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {groupId, userId};
}
