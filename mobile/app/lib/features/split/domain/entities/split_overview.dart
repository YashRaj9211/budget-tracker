import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/domain/entities/expense_entity.dart';
import 'package:flutter_app/core/domain/entities/group_entity.dart';
import 'package:flutter_app/core/domain/group_balances.dart';

/// One group card on the Split tab.
final class GroupSummary extends Equatable {
  const GroupSummary({
    required this.group,
    required this.totalSpentMinor,
    required this.myBalanceMinor,
  });

  final GroupEntity group;

  /// Sum of the group's non-settlement expenses.
  final int totalSpentMinor;

  /// Positive: owed to me. Negative: I owe.
  final int myBalanceMinor;

  String get memberNames =>
      group.members.map((member) => member.person.firstName).join(', ');

  @override
  List<Object?> get props => [group, totalSpentMinor, myBalanceMinor];
}

/// Split tab data. Totals count groups only (decision D7).
final class SplitOverview extends Equatable {
  const SplitOverview({
    required this.groups,
    required this.lentMinor,
    required this.oweMinor,
  });

  factory SplitOverview.build({
    required List<GroupEntity> groups,
    required List<ExpenseEntity> expenses,
    required String userId,
  }) {
    var lent = 0;
    var owe = 0;
    final summaries = <GroupSummary>[];
    for (final group in groups) {
      final inGroup = expenses
          .where((expense) => expense.groupId == group.id)
          .toList();
      final balances = GroupBalances.compute(
        members: [for (final member in group.members) member.person],
        expenses: inGroup,
      );
      final mine = balances.balanceOf(userId);
      if (mine > 0) {
        lent += mine;
      } else {
        owe += -mine;
      }
      summaries.add(
        GroupSummary(
          group: group,
          totalSpentMinor: inGroup
              .where((expense) => !expense.isSettlement)
              .fold(0, (sum, expense) => sum + expense.amountMinor),
          myBalanceMinor: mine,
        ),
      );
    }
    summaries.sort((a, b) => b.group.createdAt.compareTo(a.group.createdAt));
    return SplitOverview(
      groups: List.unmodifiable(summaries),
      lentMinor: lent,
      oweMinor: owe,
    );
  }

  final List<GroupSummary> groups;
  final int lentMinor;
  final int oweMinor;

  int get netMinor => lentMinor - oweMinor;

  @override
  List<Object?> get props => [groups, lentMinor, oweMinor];
}
