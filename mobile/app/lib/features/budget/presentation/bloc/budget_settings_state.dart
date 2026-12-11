import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/domain/budget_math.dart';
import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/entities/budget_entity.dart';
import 'package:flutter_app/core/error/failures.dart';

enum BudgetSettingsStatus { loading, loaded, saving, saved, failure }

/// One saved budget with its phase and counted spending.
final class BudgetListItem extends Equatable {
  const BudgetListItem({
    required this.budget,
    required this.phase,
    required this.spentMinor,
  });

  final BudgetEntity budget;
  final BudgetPhase phase;
  final int spentMinor;

  @override
  List<Object?> get props => [budget, phase, spentMinor];
}

final class BudgetSettingsState extends Equatable {
  const BudgetSettingsState({
    required this.formId,
    required this.start,
    required this.end,
    this.status = BudgetSettingsStatus.loading,
    this.limitText = '',
    this.items = const [],
    this.overlaps = false,
    this.failure,
  });

  final String formId;
  final CalendarDate start;
  final CalendarDate end;
  final BudgetSettingsStatus status;
  final String limitText;
  final List<BudgetListItem> items;

  /// The range being entered overlaps a saved budget.
  final bool overlaps;
  final Failure? failure;

  int get totalDays => end.daysSince(start) + 1;

  BudgetSettingsState copyWith({
    String? formId,
    CalendarDate? start,
    CalendarDate? end,
    BudgetSettingsStatus? status,
    String? limitText,
    List<BudgetListItem>? items,
    bool? overlaps,
    Failure? failure,
    bool clearFailure = false,
  }) => BudgetSettingsState(
    formId: formId ?? this.formId,
    start: start ?? this.start,
    end: end ?? this.end,
    status: status ?? this.status,
    limitText: limitText ?? this.limitText,
    items: List.unmodifiable(items ?? this.items),
    overlaps: overlaps ?? this.overlaps,
    failure: clearFailure ? null : failure ?? this.failure,
  );

  @override
  List<Object?> get props => [
    formId,
    start,
    end,
    status,
    limitText,
    items,
    overlaps,
    failure,
  ];
}
