import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/domain/budget_math.dart';
import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/entities/budget_entity.dart';
import 'package:flutter_app/core/domain/entities/category_entity.dart';
import 'package:flutter_app/core/domain/money.dart';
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
    this.alertThreshold = BudgetEntity.defaultAlertThreshold,
    this.showErrors = false,
    this.items = const [],
    this.categories = const [],
    this.methods = const [],
    this.overlaps = false,
    this.failure,
    this.removedCount = 0,
    this.removeFailureCount = 0,
  });

  final String formId;
  final CalendarDate start;
  final CalendarDate end;
  final BudgetSettingsStatus status;
  final String limitText;
  final int alertThreshold;

  /// Save was tapped with an invalid form.
  final bool showErrors;
  final List<BudgetListItem> items;
  final List<CategoryEntity> categories;

  /// Payment methods kept on this phone.
  final List<String> methods;

  /// The range being entered overlaps a saved budget.
  final bool overlaps;
  final Failure? failure;

  /// Bumped when a budget is deleted, or fails to delete.
  final int removedCount;
  final int removeFailureCount;

  int get totalDays => end.daysSince(start) + 1;

  int get limitMinor {
    try {
      return Money.parsePaise(limitText.replaceAll(',', ''));
    } on FormatException {
      return 0;
    }
  }

  /// Why the form cannot be saved yet, checked in the order the web does.
  ValidationReason? get formReason {
    if (end.isBefore(start)) {
      return ValidationReason.budgetDatesInvalid;
    }
    if (limitMinor <= 0) {
      return ValidationReason.budgetLimitInvalid;
    }
    return null;
  }

  BudgetSettingsState copyWith({
    String? formId,
    CalendarDate? start,
    CalendarDate? end,
    BudgetSettingsStatus? status,
    String? limitText,
    int? alertThreshold,
    bool? showErrors,
    List<BudgetListItem>? items,
    List<CategoryEntity>? categories,
    List<String>? methods,
    bool? overlaps,
    Failure? failure,
    bool clearFailure = false,
    int? removedCount,
    int? removeFailureCount,
  }) => BudgetSettingsState(
    formId: formId ?? this.formId,
    start: start ?? this.start,
    end: end ?? this.end,
    status: status ?? this.status,
    limitText: limitText ?? this.limitText,
    alertThreshold: alertThreshold ?? this.alertThreshold,
    showErrors: showErrors ?? this.showErrors,
    items: List.unmodifiable(items ?? this.items),
    categories: List.unmodifiable(categories ?? this.categories),
    methods: List.unmodifiable(methods ?? this.methods),
    overlaps: overlaps ?? this.overlaps,
    failure: clearFailure ? null : failure ?? this.failure,
    removedCount: removedCount ?? this.removedCount,
    removeFailureCount: removeFailureCount ?? this.removeFailureCount,
  );

  @override
  List<Object?> get props => [
    formId,
    start,
    end,
    status,
    limitText,
    alertThreshold,
    showErrors,
    items,
    categories,
    methods,
    overlaps,
    failure,
    removedCount,
    removeFailureCount,
  ];
}
