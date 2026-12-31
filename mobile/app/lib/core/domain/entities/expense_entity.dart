import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/entities/person_ref.dart';
import 'package:flutter_app/core/domain/entities/sync_state.dart';

enum ExpenseType {
  personal('PERSONAL'),
  income('INCOME'),
  split('SPLIT');

  const ExpenseType(this.value);

  final String value;

  static ExpenseType fromString(String? value) {
    for (final type in values) {
      if (type.value == value) {
        return type;
      }
    }
    return personal;
  }
}

enum SplitType {
  equal('EQUAL'),
  exact('EXACT'),
  percentage('PERCENTAGE'),
  shares('SHARES');

  const SplitType(this.value);

  final String value;

  static SplitType fromString(String? value) {
    for (final type in values) {
      if (type.value == value) {
        return type;
      }
    }
    return equal;
  }
}

/// One person's share of a split expense.
final class ExpenseSplitEntity extends Equatable {
  const ExpenseSplitEntity({
    required this.id,
    required this.person,
    required this.amountMinor,
    required this.splitType,
    required this.isPaid,
    this.includeInBudget = true,
    this.percentageBasisPoints,
  });

  final String id;
  final PersonRef person;
  final int amountMinor;
  final SplitType splitType;
  final bool isPaid;

  /// Whether this person counts the share in their own budget.
  final bool includeInBudget;

  /// 33.33 % → 3333.
  final int? percentageBasisPoints;

  String get userId => person.id;

  @override
  List<Object?> get props => [
    id,
    person,
    amountMinor,
    splitType,
    isPaid,
    includeInBudget,
    percentageBasisPoints,
  ];
}

/// A personal expense, income, split bill or settlement. `payer` is the
/// person who paid (the API's `userId`), not who created the record.
final class ExpenseEntity extends Equatable {
  const ExpenseEntity({
    required this.id,
    required this.amountMinor,
    required this.currency,
    required this.description,
    required this.type,
    required this.isSettlement,
    required this.includeInBudget,
    required this.expenseDate,
    required this.createdAt,
    required this.updatedAt,
    required this.payer,
    required this.splits,
    this.serverId,
    this.note,
    this.categoryId,
    this.groupId,
    this.syncState = SyncState.synced,
    this.syncError,
  });

  /// Local ID: the server ID, or `local-<uuid>` until a phone-made record
  /// is saved on the server.
  final String id;
  final String? serverId;
  final int amountMinor;
  final String currency;
  final String description;
  final String? note;
  final ExpenseType type;
  final bool isSettlement;

  /// For personal records. On a split, each [ExpenseSplitEntity] has its own.
  final bool includeInBudget;
  final CalendarDate expenseDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final PersonRef payer;
  final String? categoryId;
  final String? groupId;
  final List<ExpenseSplitEntity> splits;
  final SyncState syncState;

  /// Server message when [syncState] is failed.
  final String? syncError;

  bool get isIncome => type == ExpenseType.income;

  bool get isSplit => type == ExpenseType.split;

  /// The split of [userId], if any.
  ExpenseSplitEntity? splitOf(String userId) {
    for (final split in splits) {
      if (split.userId == userId) {
        return split;
      }
    }
    return null;
  }

  /// True when [userId] paid or has a share.
  bool involves(String userId) => payer.id == userId || splitOf(userId) != null;

  @override
  List<Object?> get props => [
    id,
    serverId,
    amountMinor,
    currency,
    description,
    note,
    type,
    isSettlement,
    includeInBudget,
    expenseDate,
    createdAt,
    updatedAt,
    payer,
    categoryId,
    groupId,
    splits,
    syncState,
    syncError,
  ];
}
