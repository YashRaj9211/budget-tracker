import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/domain/entities/person_ref.dart';

sealed class GroupDetailEvent extends Equatable {
  const GroupDetailEvent();

  @override
  List<Object?> get props => const [];
}

final class WatchGroup extends GroupDetailEvent {
  const WatchGroup({required this.groupId, required this.me});

  final String groupId;
  final PersonRef me;

  @override
  List<Object?> get props => [groupId, me];
}

final class ToggleSimplify extends GroupDetailEvent {
  const ToggleSimplify();
}

final class AddMember extends GroupDetailEvent {
  const AddMember(this.person);

  final PersonRef person;

  @override
  List<Object?> get props => [person];
}

final class RecordPayment extends GroupDetailEvent {
  const RecordPayment({
    required this.from,
    required this.to,
    required this.amountMinor,
  });

  final PersonRef from;
  final PersonRef to;
  final int amountMinor;

  @override
  List<Object?> get props => [from, to, amountMinor];
}

final class LeaveGroup extends GroupDetailEvent {
  const LeaveGroup();
}

final class DeleteGroup extends GroupDetailEvent {
  const DeleteGroup();
}
