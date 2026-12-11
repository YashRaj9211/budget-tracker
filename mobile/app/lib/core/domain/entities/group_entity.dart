import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/domain/entities/person_ref.dart';
import 'package:flutter_app/core/domain/entities/sync_state.dart';

enum GroupRole {
  admin('ADMIN'),
  member('MEMBER');

  const GroupRole(this.value);

  final String value;

  static GroupRole fromString(String? value) =>
      value == admin.value ? admin : member;
}

final class GroupMemberEntity extends Equatable {
  const GroupMemberEntity({
    required this.person,
    required this.role,
    required this.joinedAt,
  });

  final PersonRef person;
  final GroupRole role;
  final DateTime joinedAt;

  String get userId => person.id;

  @override
  List<Object?> get props => [person, role, joinedAt];
}

final class GroupEntity extends Equatable {
  const GroupEntity({
    required this.id,
    required this.name,
    required this.simplifyDebts,
    required this.createdAt,
    required this.members,
    this.serverId,
    this.description,
    this.syncState = SyncState.synced,
    this.syncError,
  });

  final String id;
  final String? serverId;
  final String name;
  final String? description;
  final bool simplifyDebts;
  final DateTime createdAt;
  final List<GroupMemberEntity> members;
  final SyncState syncState;
  final String? syncError;

  bool isAdmin(String userId) => members.any(
    (member) => member.userId == userId && member.role == GroupRole.admin,
  );

  @override
  List<Object?> get props => [
    id,
    serverId,
    name,
    description,
    simplifyDebts,
    createdAt,
    members,
    syncState,
    syncError,
  ];
}
