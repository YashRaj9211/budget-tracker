import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/domain/budget_math.dart';
import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/feed.dart';

/// Spending of one category in a month. [categoryId] is null for "Other".
final class CategoryTotal extends Equatable {
  const CategoryTotal({
    required this.categoryId,
    required this.amountMinor,
    required this.sharePercent,
  });

  final String? categoryId;
  final int amountMinor;

  /// Share of the month's spending, 0–100.
  final double sharePercent;

  @override
  List<Object?> get props => [categoryId, amountMinor, sharePercent];
}

/// A category this month next to last month.
final class CategoryComparison extends Equatable {
  const CategoryComparison({
    required this.categoryId,
    required this.currentMinor,
    required this.previousMinor,
    required this.changePercent,
  });

  final String? categoryId;
  final int currentMinor;
  final int previousMinor;

  /// Null when there was nothing last month.
  final double? changePercent;

  @override
  List<Object?> get props => [
    categoryId,
    currentMinor,
    previousMinor,
    changePercent,
  ];
}

final class DailyPoint extends Equatable {
  const DailyPoint({
    required this.date,
    required this.spentMinor,
    required this.incomeMinor,
    required this.runningMinor,
  });

  final CalendarDate date;
  final int spentMinor;
  final int incomeMinor;

  /// Spending from the 1st up to this day.
  final int runningMinor;

  @override
  List<Object?> get props => [date, spentMinor, incomeMinor, runningMinor];
}

final class WeekdayPoint extends Equatable {
  const WeekdayPoint({
    required this.weekday,
    required this.totalMinor,
    required this.averageMinor,
    required this.dateCount,
  });

  /// Monday = 1 … Sunday = 7.
  final int weekday;
  final int totalMinor;

  /// Total ÷ number of dates with spending on this weekday.
  final int averageMinor;
  final int dateCount;

  @override
  List<Object?> get props => [weekday, totalMinor, averageMinor, dateCount];
}

final class MonthPoint extends Equatable {
  const MonthPoint({
    required this.month,
    required this.spentMinor,
    required this.incomeMinor,
  });

  final YearMonth month;
  final int spentMinor;
  final int incomeMinor;

  int get savedMinor => incomeMinor - spentMinor;

  @override
  List<Object?> get props => [month, spentMinor, incomeMinor];
}

/// One "What stands out" sentence, rendered by the presentation layer.
sealed class Insight extends Equatable {
  const Insight();

  @override
  List<Object?> get props => const [];
}

final class NoSpendingInsight extends Insight {
  const NoSpendingInsight();
}

final class ChangeInsight extends Insight {
  const ChangeInsight({required this.percent, required this.differenceMinor});

  /// Signed percent vs last month; |percent| <= 5 means "about the same".
  final double percent;
  final int differenceMinor;

  @override
  List<Object?> get props => [percent, differenceMinor];
}

final class TopCategoryInsight extends Insight {
  const TopCategoryInsight({
    required this.categoryId,
    required this.sharePercent,
    required this.amountMinor,
  });

  final String? categoryId;
  final double sharePercent;
  final int amountMinor;

  @override
  List<Object?> get props => [categoryId, sharePercent, amountMinor];
}

final class CategoryJumpInsight extends Insight {
  const CategoryJumpInsight({required this.categoryId, required this.percent});

  final String? categoryId;
  final double percent;

  @override
  List<Object?> get props => [categoryId, percent];
}

final class BusiestWeekdayInsight extends Insight {
  const BusiestWeekdayInsight({
    required this.weekday,
    required this.averageMinor,
  });

  final int weekday;
  final int averageMinor;

  @override
  List<Object?> get props => [weekday, averageMinor];
}

final class SavedInsight extends Insight {
  const SavedInsight({required this.ratePercent});

  final double ratePercent;

  @override
  List<Object?> get props => [ratePercent];
}

final class OverspentIncomeInsight extends Insight {
  const OverspentIncomeInsight({required this.overMinor});

  final int overMinor;

  @override
  List<Object?> get props => [overMinor];
}

final class BudgetOverInsight extends Insight {
  const BudgetOverInsight({required this.overMinor});

  final int overMinor;

  @override
  List<Object?> get props => [overMinor];
}

final class BudgetOffPaceInsight extends Insight {
  const BudgetOffPaceInsight({
    required this.projectedMinor,
    required this.overMinor,
    required this.safePerDayMinor,
  });

  final int projectedMinor;
  final int overMinor;
  final int safePerDayMinor;

  @override
  List<Object?> get props => [projectedMinor, overMinor, safePerDayMinor];
}

final class BudgetOnTrackInsight extends Insight {
  const BudgetOnTrackInsight({required this.safePerDayMinor});

  final int safePerDayMinor;

  @override
  List<Object?> get props => [safePerDayMinor];
}

/// Month analytics from feed items (port of `web/src/utils/analytics.ts`):
/// settlements are already excluded and splits count as my share.
abstract final class MonthAnalytics {
  static const double _percent = 100;

  /// Within ±5% of last month counts as "about the same".
  static const double sameBand = 5;
  static const int _jumpMinMinor = 20000;
  static const double _jumpMinPercent = 25;
  static const int _minWeekdays = 3;
  static const double _goodSavingsPercent = 20;
  static const int trendMonths = 6;
  static const int _daysPerWeek = 7;

  /// `(current − previous) / previous × 100`; null when previous is 0.
  static double? changePercent(int current, int previous) =>
      previous == 0 ? null : (current - previous) / previous * _percent;

  /// Saved ÷ income × 100; null without income.
  static double? savingsRate(int incomeMinor, int spentMinor) =>
      incomeMinor <= 0
      ? null
      : (incomeMinor - spentMinor) / incomeMinor * _percent;

  /// Largest first.
  static List<CategoryTotal> categoryTotals(List<FeedItem> items) {
    final totals = <String?, int>{};
    for (final item in items) {
      if (item.isIncome) {
        continue;
      }
      final id = item.expense.categoryId;
      totals[id] = (totals[id] ?? 0) + item.amountMinor;
    }
    final spent = totals.values.fold<int>(0, (sum, value) => sum + value);
    final list = [
      for (final entry in totals.entries)
        if (entry.value > 0)
          CategoryTotal(
            categoryId: entry.key,
            amountMinor: entry.value,
            sharePercent: spent == 0 ? 0 : entry.value / spent * _percent,
          ),
    ]..sort((a, b) => b.amountMinor.compareTo(a.amountMinor));
    return list;
  }

  static List<CategoryComparison> compareCategories(
    List<FeedItem> current,
    List<FeedItem> previous,
  ) {
    final now = {
      for (final total in categoryTotals(current))
        total.categoryId: total.amountMinor,
    };
    final before = {
      for (final total in categoryTotals(previous))
        total.categoryId: total.amountMinor,
    };
    final ids = {...now.keys, ...before.keys};
    final list = [
      for (final id in ids)
        CategoryComparison(
          categoryId: id,
          currentMinor: now[id] ?? 0,
          previousMinor: before[id] ?? 0,
          changePercent: changePercent(now[id] ?? 0, before[id] ?? 0),
        ),
    ]..sort((a, b) => b.currentMinor.compareTo(a.currentMinor));
    return list;
  }

  static List<DailyPoint> daily(List<FeedItem> items, YearMonth month) {
    final spent = List<int>.filled(month.dayCount, 0);
    final income = List<int>.filled(month.dayCount, 0);
    for (final item in items) {
      if (!month.contains(item.date)) {
        continue;
      }
      if (item.isIncome) {
        income[item.date.day - 1] += item.amountMinor;
      } else {
        spent[item.date.day - 1] += item.amountMinor;
      }
    }
    var running = 0;
    return [
      for (var day = 1; day <= month.dayCount; day++)
        DailyPoint(
          date: CalendarDate(month.year, month.month, day),
          spentMinor: spent[day - 1],
          incomeMinor: income[day - 1],
          runningMinor: running += spent[day - 1],
        ),
    ];
  }

  /// Monday first.
  static List<WeekdayPoint> weekdays(List<FeedItem> items) {
    final totals = List<int>.filled(_daysPerWeek, 0);
    final dates = List<Set<CalendarDate>>.generate(
      _daysPerWeek,
      (_) => <CalendarDate>{},
    );
    for (final item in items) {
      if (item.isIncome) {
        continue;
      }
      final index = item.date.weekday - 1;
      totals[index] += item.amountMinor;
      dates[index].add(item.date);
    }
    return [
      for (var index = 0; index < _daysPerWeek; index++)
        WeekdayPoint(
          weekday: index + 1,
          totalMinor: totals[index],
          averageMinor: dates[index].isEmpty
              ? 0
              : (totals[index] / dates[index].length).round(),
          dateCount: dates[index].length,
        ),
    ];
  }

  /// [trendMonths] months ending at [month], oldest first, empty ones too.
  static List<MonthPoint> trend(List<FeedItem> items, YearMonth month) {
    return [
      for (var offset = trendMonths - 1; offset >= 0; offset--)
        _monthPoint(items, month.addMonths(-offset)),
    ];
  }

  static MonthPoint _monthPoint(List<FeedItem> items, YearMonth month) {
    final inMonth = Feed.inMonth(items, month);
    return MonthPoint(
      month: month,
      spentMinor: Feed.spent(inMonth),
      incomeMinor: Feed.income(inMonth),
    );
  }

  /// "What stands out", in the web's order.
  static List<Insight> insights({
    required List<FeedItem> current,
    required List<FeedItem> previous,
    BudgetAnalytics? budget,
  }) {
    final spent = Feed.spent(current);
    if (spent == 0) {
      return const [NoSpendingInsight()];
    }
    final out = <Insight>[];
    final previousSpent = Feed.spent(previous);
    final change = changePercent(spent, previousSpent);
    if (change != null) {
      out.add(
        ChangeInsight(
          percent: change,
          differenceMinor: (spent - previousSpent).abs(),
        ),
      );
    }

    final categories = categoryTotals(current);
    if (categories.isNotEmpty) {
      final top = categories.first;
      out.add(
        TopCategoryInsight(
          categoryId: top.categoryId,
          sharePercent: top.sharePercent,
          amountMinor: top.amountMinor,
        ),
      );
    }

    final jumps =
        compareCategories(current, previous).where((comparison) {
          final percent = comparison.changePercent;
          return percent != null &&
              comparison.currentMinor - comparison.previousMinor >=
                  _jumpMinMinor &&
              percent >= _jumpMinPercent;
        }).toList()..sort(
          (a, b) => (b.currentMinor - b.previousMinor).compareTo(
            a.currentMinor - a.previousMinor,
          ),
        );
    if (jumps.isNotEmpty) {
      final jump = jumps.first;
      out.add(
        CategoryJumpInsight(
          categoryId: jump.categoryId,
          percent: jump.changePercent ?? 0,
        ),
      );
    }

    final days = weekdays(current).where((day) => day.dateCount > 0).toList();
    if (days.length >= _minWeekdays) {
      days.sort((a, b) => b.averageMinor.compareTo(a.averageMinor));
      out.add(
        BusiestWeekdayInsight(
          weekday: days.first.weekday,
          averageMinor: days.first.averageMinor,
        ),
      );
    }

    final income = Feed.income(current);
    final rate = savingsRate(income, spent);
    if (rate != null) {
      if (rate >= _goodSavingsPercent) {
        out.add(SavedInsight(ratePercent: rate));
      } else if (rate < 0) {
        out.add(OverspentIncomeInsight(overMinor: spent - income));
      }
    }

    if (budget != null) {
      if (budget.status == BudgetStatus.over) {
        out.add(BudgetOverInsight(overMinor: -budget.remainingMinor));
      } else if (budget.daysElapsed > 0 && budget.daysLeft > 0) {
        if (budget.projectedMinor > budget.budget.amountMinor) {
          out.add(
            BudgetOffPaceInsight(
              projectedMinor: budget.projectedMinor,
              overMinor: budget.projectedMinor - budget.budget.amountMinor,
              safePerDayMinor: budget.safePerDayMinor,
            ),
          );
        } else {
          out.add(
            BudgetOnTrackInsight(safePerDayMinor: budget.safePerDayMinor),
          );
        }
      }
    }
    return out;
  }
}
