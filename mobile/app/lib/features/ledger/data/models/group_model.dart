import 'package:drift/drift.dart';

import 'package:flutter_app/core/database/app_database.dart';
import 'package:flutter_app/core/database/daos/groups_dao.dart';
import 'package:flutter_app/core/utils/json_reader.dart';
import 'package:flutter_app/features/ledger/data/models/expense_changes_model.dart';
import 'package:flutter_app/features/ledger/data/models/expense_model.dart';
import 'package:flutter_app/features/ledger/data/models/person_model.dart';

class GroupMemberModel {
  const GroupMemberModel({
    required this.user,
    required this.role,
    required this.joinedAt,
  });

  factory GroupMemberModel.fromJson(Map<String, dynamic> json) {
    final userId = JsonReader.id(json[_userId]);
    return GroupMemberModel(
      user: PersonModel.fromJson(JsonReader.optionalMap(json[_user]), userId),
      role: JsonReader.string(json[_role]),
      joinedAt: JsonReader.dateTime(json[_joinedAt]),
    );
  }

  static const String _userId = 'userId';
  static const String _user = 'user';
  static const String _role = 'role';
  static const String _joinedAt = 'joinedAt';

  final PersonModel user;
  final String role;
  final DateTime joinedAt;
}

class GroupModel {
  const GroupModel({
    required this.id,
    required this.name,
    required this.description,
    required this.simplifyDebts,
    required this.createdAt,
    required this.members,
  });

  factory GroupModel.fromJson(Map<String, dynamic> json) => GroupModel(
    id: JsonReader.id(json[_id]),
    name: JsonReader.string(json[_name]),
    description: JsonReader.optionalString(json[_description]),
    simplifyDebts: JsonReader.boolean(json[_simplifyDebts]),
    createdAt: JsonReader.dateTime(json[_createdAt]),
    members: JsonReader.mapList(json[_members])
        .map(GroupMemberModel.fromJson)
        .toList(),
  );

  static const String _id = 'id';
  static const String _name = 'name';
  static const String _description = 'description';
  static const String _simplifyDebts = 'simplifyDebts';
  static const String _createdAt = 'createdAt';
  static const String _members = 'members';

  final String id;
  final String name;
  final String? description;
  final bool simplifyDebts;
  final DateTime createdAt;
  final List<GroupMemberModel> members;

  Set<String> get memberIds => {for (final member in members) member.user.id};

  GroupRecord toRecord() => GroupRecord(
    group: SplitGroupsCompanion.insert(
      id: id,
      serverId: Value(id),
      name: name,
      description: Value(description),
      simplifyDebts: simplifyDebts,
      createdAt: createdAt,
    ),
    members: [
      for (final member in members)
        GroupMembersCompanion.insert(
          groupId: id,
          userId: member.user.id,
          role: member.role,
          joinedAt: member.joinedAt,
          userName: Value(member.user.name),
          username: Value(member.user.username),
        ),
    ],
  );
}

/// `GET /split/overview`.
class SplitOverviewModel {
  const SplitOverviewModel({
    required this.groups,
    required this.expenses,
    this.ids,
  });

  factory SplitOverviewModel.fromJson(Map<String, dynamic> json) =>
      SplitOverviewModel(
        groups: JsonReader.mapList(json[_groups])
            .map(GroupModel.fromJson)
            .toList(),
        expenses: JsonReader.mapList(json[_expenses])
            .map(ExpenseModel.fromJson)
            .toList(),
        ids: ExpenseChangesModel.idsFrom(json[ExpenseChangesModel.idsKey]),
      );

  /// Every expense the user can see, when [expenses] holds only what
  /// changed. Null when [expenses] is the whole list.
  final Set<String>? ids;

  static const String _groups = 'groups';
  static const String _expenses = 'expenses';

  final List<GroupModel> groups;
  final List<ExpenseModel> expenses;
}
