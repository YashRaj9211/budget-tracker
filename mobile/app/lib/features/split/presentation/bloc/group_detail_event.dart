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

final class AddMembers extends GroupDetailEvent {
  const AddMembers(this.people);

  final List<PersonRef> people;

  @override
  List<Object?> get props => [people];
}

final class DeleteGroupExpense extends GroupDetailEvent {
  const DeleteGroupExpense(this.expenseId);

  final String expenseId;

  @override
  List<Object?> get props => [expenseId];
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
