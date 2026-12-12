import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/domain/entities/expense_entity.dart';
import 'package:flutter_app/core/domain/entities/group_entity.dart';
import 'package:flutter_app/core/domain/entities/person_ref.dart';
import 'package:flutter_app/core/domain/group_balances.dart';
import 'package:flutter_app/core/error/failures.dart';

enum GroupDetailStatus { loading, loaded, notFound, working, left, failure }

final class GroupDetailState extends Equatable {
  const GroupDetailState({
    this.status = GroupDetailStatus.loading,
    this.group,
    this.expenses = const [],
    this.balances,
    this.me,
    this.categoryNames = const {},
    this.failure,
    this.actionCount = 0,
    this.actionFailureCount = 0,
    this.toggleFailureCount = 0,
  });

  final GroupDetailStatus status;
  final GroupEntity? group;

  /// Newest first.
  final List<ExpenseEntity> expenses;
  final GroupBalances? balances;
  final PersonRef? me;
  final Map<String, String> categoryNames;
  final Failure? failure;

  /// Bumped when a payment, member add or expense delete succeeds.
  final int actionCount;

  /// Bumped when a payment, member add or expense delete fails; those
  /// failures are shown by the status sheet, not the page.
  final int actionFailureCount;

  /// Bumped when turning simplify debts on or off fails.
  final int toggleFailureCount;

  List<Debt> get debts =>
      balances?.debts(simplify: group?.simplifyDebts ?? false) ?? const [];

  bool get isAdmin {
    final id = me?.id;
    return group?.members.any(
          (member) => member.userId == id && member.role == GroupRole.admin,
        ) ??
        false;
  }

  GroupDetailState copyWith({
    GroupDetailStatus? status,
    GroupEntity? group,
    List<ExpenseEntity>? expenses,
    GroupBalances? balances,
    PersonRef? me,
    Map<String, String>? categoryNames,
    Failure? failure,
    bool clearFailure = false,
    int? actionCount,
    int? actionFailureCount,
    int? toggleFailureCount,
  }) => GroupDetailState(
    status: status ?? this.status,
    group: group ?? this.group,
    expenses: List.unmodifiable(expenses ?? this.expenses),
    balances: balances ?? this.balances,
    me: me ?? this.me,
    categoryNames: categoryNames ?? this.categoryNames,
    failure: clearFailure ? null : failure ?? this.failure,
    actionCount: actionCount ?? this.actionCount,
    actionFailureCount: actionFailureCount ?? this.actionFailureCount,
    toggleFailureCount: toggleFailureCount ?? this.toggleFailureCount,
  );

  @override
  List<Object?> get props => [
    status,
    group,
    expenses,
    balances,
    me,
    categoryNames,
    failure,
    actionCount,
    actionFailureCount,
    toggleFailureCount,
  ];
}
