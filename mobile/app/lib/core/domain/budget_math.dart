import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/entities/budget_entity.dart';
import 'package:flutter_app/core/domain/feed.dart';

enum BudgetStatus { safe, watch, over }

enum BudgetPhase { active, upcoming, past }

/// How the active budget is going.
enum BudgetMood { happy, watchful, over }

/// Home budget card values, always about today.
final class BudgetCardSummary extends Equatable {
  const BudgetCardSummary({
    required this.budget,
    required this.spentMinor,
    required this.spentTodayMinor,
    required this.dailyAllowanceMinor,
    required this.daysRemaining,
    required this.progressPercent,
    required this.isOverToday,
  });

  final BudgetEntity budget;
  final int spentMinor;
  final int spentTodayMinor;
  final int dailyAllowanceMinor;
  final int daysRemaining;
  final int progressPercent;
  final bool isOverToday;

  BudgetMood get mood => isOverToday || spentMinor > budget.amountMinor
      ? BudgetMood.over
      : progressPercent >= budget.alertThreshold
      ? BudgetMood.watchful
      : BudgetMood.happy;

  @override
  List<Object?> get props => [
    budget,
    spentMinor,
    spentTodayMinor,
    dailyAllowanceMinor,
    daysRemaining,
    progressPercent,
    isOverToday,
  ];
}

/// Values for the Analytics "Budget" tab.
final class BudgetAnalytics extends Equatable {
  const BudgetAnalytics({
    required this.budget,
    required this.spentMinor,
    required this.remainingMinor,
    required this.totalDays,
    required this.daysElapsed,
    required this.daysLeft,
    required this.averagePerDayMinor,
    required this.projectedMinor,
    required this.safePerDayMinor,
    required this.percentUsed,
    required this.status,
    required this.burn,
  });

  final BudgetEntity budget;
  final int spentMinor;

  /// May be negative.
  final int remainingMinor;
  final int totalDays;
  final int daysElapsed;

  /// Days after today.
  final int daysLeft;
  final int averagePerDayMinor;
  final int projectedMinor;
  final int safePerDayMinor;
  final int percentUsed;
  final BudgetStatus status;

  /// One point per day: ideal running total and actual (null after today).
  final List<BurnPoint> burn;

  @override
  List<Object?> get props => [
    budget,
    spentMinor,
    remainingMinor,
    totalDays,
    daysElapsed,
    daysLeft,
    averagePerDayMinor,
    projectedMinor,
    safePerDayMinor,
    percentUsed,
    status,
    burn,
  ];
}

final class BurnPoint extends Equatable {
  const BurnPoint({
    required this.day,
    required this.idealMinor,
    this.actualMinor,
  });

  /// 1-based day of the budget.
  final int day;
  final int idealMinor;
  final int? actualMinor;

  @override
  List<Object?> get props => [day, idealMinor, actualMinor];
}

/// Budget rules from `04-domain-rules.md`.
abstract final class BudgetMath {
  static const int alertPercent = 80;
  static const int fullPercent = 100;

  /// Newest start first, like `GET /budgets`.
  static List<BudgetEntity> sorted(List<BudgetEntity> budgets) =>
      [...budgets]..sort((a, b) => b.startDate.compareTo(a.startDate));

  /// The first budget (newest start first) that covers [today].
  static BudgetEntity? active(List<BudgetEntity> budgets, CalendarDate today) {
    for (final budget in sorted(budgets)) {
      if (budget.covers(today)) {
        return budget;
      }
    }
    return null;
  }

  static BudgetPhase phase(BudgetEntity budget, CalendarDate today) {
    if (today.isBefore(budget.startDate)) {
      return BudgetPhase.upcoming;
    }
    if (today.isAfter(budget.endDate)) {
      return BudgetPhase.past;
    }
    return BudgetPhase.active;
  }

  /// Counted spending of [items] inside [budget]'s range.
  static int spentIn(BudgetEntity budget, Iterable<FeedItem> items) => items
      .where((item) => budget.covers(item.date))
      .fold<int>(0, (sum, item) => sum + item.budgetSpendMinor);

  static BudgetCardSummary card({
    required BudgetEntity budget,
    required List<FeedItem> items,
    required CalendarDate today,
  }) {
    var spent = 0;
    var spentBeforeToday = 0;
    var spentToday = 0;
    for (final item in items) {
      if (!budget.covers(item.date)) {
        continue;
      }
      final value = item.budgetSpendMinor;
      spent += value;
      if (item.date.isBefore(today)) {
        spentBeforeToday += value;
      } else if (item.date == today) {
        spentToday += value;
      }
    }
    final daysRemaining = budget.endDate.daysSince(today) + 1;
    final leftBeforeToday = budget.amountMinor - spentBeforeToday;
    final allowance = daysRemaining > 0 ? leftBeforeToday ~/ daysRemaining : 0;
    final dailyAllowance = allowance < 0 ? 0 : allowance;
    final progress = budget.amountMinor <= 0
        ? fullPercent
        : (spent * fullPercent / budget.amountMinor).round();
    return BudgetCardSummary(
      budget: budget,
      spentMinor: spent,
      spentTodayMinor: spentToday,
      dailyAllowanceMinor: dailyAllowance,
      daysRemaining: daysRemaining,
      progressPercent: progress > fullPercent ? fullPercent : progress,
      isOverToday:
          daysRemaining > 0 && spentToday * daysRemaining > leftBeforeToday,
    );
  }

  static BudgetAnalytics analytics({
    required BudgetEntity budget,
    required List<FeedItem> items,
    required CalendarDate today,
  }) {
    final totalDays = budget.totalDays;
    final elapsedRaw = today.daysSince(budget.startDate) + 1;
    final daysElapsed = elapsedRaw < 0
        ? 0
        : (elapsedRaw > totalDays ? totalDays : elapsedRaw);
    final daysLeft = totalDays - daysElapsed;

    final perDay = List<int>.filled(totalDays, 0);
    for (final item in items) {
      if (!budget.covers(item.date)) {
        continue;
      }
      perDay[item.date.daysSince(budget.startDate)] += item.budgetSpendMinor;
    }
    final spent = perDay.fold<int>(0, (sum, value) => sum + value);
    final remaining = budget.amountMinor - spent;
    final average = daysElapsed > 0 ? spent ~/ daysElapsed : 0;
    final projected = average * totalDays;
    final safePerDay = daysLeft > 0
        ? (remaining > 0 ? remaining : 0) ~/ daysLeft
        : 0;
    final percentUsed = budget.amountMinor > 0
        ? (spent * fullPercent / budget.amountMinor).round()
        : 0;
    final status = spent > budget.amountMinor
        ? BudgetStatus.over
        : (projected > budget.amountMinor || percentUsed >= alertPercent)
        ? BudgetStatus.watch
        : BudgetStatus.safe;

    final burn = <BurnPoint>[];
    var running = 0;
    for (var day = 1; day <= totalDays; day++) {
      running += perDay[day - 1];
      burn.add(
        BurnPoint(
          day: day,
          idealMinor: (budget.amountMinor * day / totalDays).round(),
          actualMinor: day <= daysElapsed ? running : null,
        ),
      );
    }
    return BudgetAnalytics(
      budget: budget,
      spentMinor: spent,
      remainingMinor: remaining,
      totalDays: totalDays,
      daysElapsed: daysElapsed,
      daysLeft: daysLeft,
      averagePerDayMinor: average,
      projectedMinor: projected,
      safePerDayMinor: safePerDay,
      percentUsed: percentUsed,
      status: status,
      burn: List.unmodifiable(burn),
    );
  }
}
