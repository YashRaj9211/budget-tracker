import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/entities/expense_entity.dart';
import 'package:flutter_app/core/domain/entities/person_ref.dart';

/// One share of a split being saved.
final class DraftSplit extends Equatable {
  const DraftSplit({
    required this.person,
    required this.amountMinor,
    required this.splitType,
    required this.isPaid,
    this.includeInBudget = true,
    this.percentageBasisPoints,
  });

  final PersonRef person;
  final int amountMinor;
  final SplitType splitType;
  final bool isPaid;
  final bool includeInBudget;
  final int? percentageBasisPoints;

  @override
  List<Object?> get props => [
    person,
    amountMinor,
    splitType,
    isPaid,
    includeInBudget,
    percentageBasisPoints,
  ];
}

/// What the user entered for a new or edited record.
final class ExpenseDraft extends Equatable {
  const ExpenseDraft({
    required this.type,
    required this.amountMinor,
    required this.description,
    required this.expenseDate,
    required this.payer,
    this.currency = 'INR',
    this.note,
    this.categoryId,
    this.groupId,
    this.includeInBudget = true,
    this.isSettlement = false,
    this.splits = const [],
  });

  final ExpenseType type;
  final int amountMinor;
  final String currency;
  final String description;
  final String? note;
  final String? categoryId;
  final CalendarDate expenseDate;

  /// Local group ID.
  final String? groupId;
  final bool includeInBudget;
  final bool isSettlement;

  /// Who paid. For personal and income records, the signed-in user.
  final PersonRef payer;
  final List<DraftSplit> splits;

  @override
  List<Object?> get props => [
    type,
    amountMinor,
    currency,
    description,
    note,
    categoryId,
    expenseDate,
    groupId,
    includeInBudget,
    isSettlement,
    payer,
    splits,
  ];
}
