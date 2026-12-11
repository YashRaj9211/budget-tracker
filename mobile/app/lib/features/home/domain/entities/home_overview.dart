import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/data/entry_preferences_store.dart';

import 'package:flutter_app/core/domain/budget_math.dart';
import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/category_suggestion.dart';
import 'package:flutter_app/core/domain/entities/budget_entity.dart';
import 'package:flutter_app/core/domain/feed.dart';
import 'package:flutter_app/core/domain/month_analytics.dart';
import 'package:flutter_app/features/home/domain/entities/home_data.dart';

/// One category in the snapshot bar.
final class SnapshotCategory extends Equatable {
  const SnapshotCategory({
    required this.name,
    required this.sharePercent,
    required this.amountMinor,
  });

  final String name;
  final double sharePercent;
  final int amountMinor;

  @override
  List<Object?> get props => [name, sharePercent, amountMinor];
}

/// "Spent this month" card. Absent when nothing was spent.
final class HomeSnapshot extends Equatable {
  const HomeSnapshot({
    required this.spentMinor,
    required this.changePercent,
    required this.previousMonth,
    required this.daily,
    required this.lastDay,
    required this.categories,
  });

  final int spentMinor;

  /// Null when last month had no spending.
  final double? changePercent;
  final YearMonth previousMonth;
  final List<DailyPoint> daily;

  /// Last day to draw: today in the current month, otherwise the month end.
  final int lastDay;
  final List<SnapshotCategory> categories;

  @override
  List<Object?> get props => [
    spentMinor,
    changePercent,
    previousMonth,
    daily,
    lastDay,
    categories,
  ];
}

/// What Home shows for a month (`05-screens.md`, "Home").
final class HomeOverview extends Equatable {
  const HomeOverview({
    required this.days,
    required this.budgetCard,
    required this.snapshot,
    required this.budgetSpentMinor,
    required this.categoryNames,
    this.meta = const {},
  });

  /// Builds the overview for [userId]. With [budgetOnly], the list shows
  /// the counted expenses of the active budget instead of the month.
  factory HomeOverview.build({
    required HomeData data,
    required String userId,
    required YearMonth month,
    required CalendarDate today,
    required bool budgetOnly,
  }) {
    final items = Feed.build(data.expenses, userId);
    final names = {
      for (final category in data.categories) category.id: category.name,
    };
    final budget = BudgetMath.active(data.budgets, today);
    final card = budget == null
        ? null
        : BudgetMath.card(budget: budget, items: items, today: today);
    final listed = budget != null && budgetOnly
        ? items
              .where((item) => item.countsInBudget && budget.covers(item.date))
              .toList()
        : Feed.inMonth(items, month);
    return HomeOverview(
      days: List.unmodifiable(Feed.groupByDay(listed)),
      budgetCard: card,
      snapshot: _snapshot(items, month, today, names),
      budgetSpentMinor: budget == null ? 0 : BudgetMath.spentIn(budget, items),
      categoryNames: Map.unmodifiable(names),
      meta: data.meta,
    );
  }

  static HomeSnapshot? _snapshot(
    List<FeedItem> items,
    YearMonth month,
    CalendarDate today,
    Map<String, String> names,
  ) {
    final current = Feed.inMonth(items, month);
    final spent = Feed.spent(current);
    if (spent == 0) {
      return null;
    }
    final previous = month.addMonths(-1);
    final previousSpent = Feed.spent(Feed.inMonth(items, previous));
    return HomeSnapshot(
      spentMinor: spent,
      changePercent: MonthAnalytics.changePercent(spent, previousSpent),
      previousMonth: previous,
      daily: MonthAnalytics.daily(items, month),
      lastDay: today.yearMonth == month ? today.day : month.dayCount,
      categories: [
        for (final total in MonthAnalytics.categoryTotals(current))
          SnapshotCategory(
            name: names[total.categoryId] ?? CategorySuggestion.other,
            sharePercent: total.sharePercent,
            amountMinor: total.amountMinor,
          ),
      ],
    );
  }

  final List<FeedDay> days;
  final BudgetCardSummary? budgetCard;
  final HomeSnapshot? snapshot;

  /// Counted spending in the active budget (for the "Budget expenses" header).
  final int budgetSpentMinor;
  final Map<String, String> categoryNames;
  final Map<String, EntryMeta> meta;

  BudgetEntity? get activeBudget => budgetCard?.budget;

  @override
  List<Object?> get props => [
    days,
    budgetCard,
    snapshot,
    budgetSpentMinor,
    categoryNames,
  ];
}
