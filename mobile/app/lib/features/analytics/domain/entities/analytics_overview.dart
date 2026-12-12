import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/domain/budget_math.dart';
import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/category_suggestion.dart';
import 'package:flutter_app/core/domain/feed.dart';
import 'package:flutter_app/core/domain/month_analytics.dart';
import 'package:flutter_app/features/home/domain/entities/home_data.dart';

/// A category in the donut and the comparison list, with its name.
final class NamedCategoryTotal extends Equatable {
  const NamedCategoryTotal({
    required this.name,
    required this.amountMinor,
    required this.sharePercent,
  });

  final String name;
  final int amountMinor;
  final double sharePercent;

  @override
  List<Object?> get props => [name, amountMinor, sharePercent];
}

final class NamedCategoryComparison extends Equatable {
  const NamedCategoryComparison({
    required this.name,
    required this.currentMinor,
    required this.previousMinor,
  });

  final String name;
  final int currentMinor;
  final int previousMinor;

  @override
  List<Object?> get props => [name, currentMinor, previousMinor];
}

/// Money in and out of one payment method (`accountTotals` in `analytics.ts`).
final class AccountTotal extends Equatable {
  const AccountTotal({
    required this.name,
    required this.incomeMinor,
    required this.expenseMinor,
  });

  final String name;
  final int incomeMinor;
  final int expenseMinor;

  @override
  List<Object?> get props => [name, incomeMinor, expenseMinor];
}

/// Everything the Analytics tabs show for one month.
final class AnalyticsOverview extends Equatable {
  const AnalyticsOverview({
    required this.spentMinor,
    required this.incomeMinor,
    required this.savedMinor,
    required this.previousSpentMinor,
    required this.previousIncomeMinor,
    required this.accounts,
    required this.savingsRate,
    required this.insights,
    required this.categories,
    required this.comparison,
    required this.trend,
    required this.daily,
    required this.weekdays,
    required this.budget,
    required this.categoryNames,
  });

  factory AnalyticsOverview.build({
    required HomeData data,
    required String userId,
    required YearMonth month,
    required CalendarDate today,
  }) {
    final items = Feed.build(data.expenses, userId);
    final names = {
      for (final category in data.categories) category.id: category.name,
    };
    String nameOf(String? id) => names[id] ?? CategorySuggestion.other;
    final current = Feed.inMonth(items, month);
    final previous = Feed.inMonth(items, month.addMonths(-1));
    final spent = Feed.spent(current);
    final income = Feed.income(current);
    final accounts = <String, (int, int)>{};
    for (final item in current) {
      // Records without a payment method count as cash, as on the web.
      final name = data.meta[item.expense.id]?.account ?? accountFallback;
      final (inMinor, outMinor) = accounts[name] ?? (0, 0);
      accounts[name] = item.isIncome
          ? (inMinor + item.amountMinor, outMinor)
          : (inMinor, outMinor + item.amountMinor);
    }
    final active = BudgetMath.active(data.budgets, today);
    final budget = active == null
        ? null
        : BudgetMath.analytics(budget: active, items: items, today: today);
    return AnalyticsOverview(
      spentMinor: spent,
      incomeMinor: income,
      savedMinor: income - spent,
      previousSpentMinor: Feed.spent(previous),
      previousIncomeMinor: Feed.income(previous),
      accounts:
          [
            for (final entry in accounts.entries)
              AccountTotal(
                name: entry.key,
                incomeMinor: entry.value.$1,
                expenseMinor: entry.value.$2,
              ),
          ]..sort(
            (a, b) => (b.incomeMinor + b.expenseMinor).compareTo(
              a.incomeMinor + a.expenseMinor,
            ),
          ),
      savingsRate: MonthAnalytics.savingsRate(income, spent),
      insights: MonthAnalytics.insights(
        current: current,
        previous: previous,
        budget: budget,
      ),
      categories: [
        for (final total in MonthAnalytics.categoryTotals(current))
          NamedCategoryTotal(
            name: nameOf(total.categoryId),
            amountMinor: total.amountMinor,
            sharePercent: total.sharePercent,
          ),
      ],
      comparison: [
        for (final row in MonthAnalytics.compareCategories(current, previous))
          NamedCategoryComparison(
            name: nameOf(row.categoryId),
            currentMinor: row.currentMinor,
            previousMinor: row.previousMinor,
          ),
      ],
      trend: MonthAnalytics.trend(items, month),
      daily: MonthAnalytics.daily(items, month),
      weekdays: MonthAnalytics.weekdays(current),
      budget: budget,
      categoryNames: Map.unmodifiable(names),
    );
  }

  /// Payment method shown for records saved without one.
  static const String accountFallback = 'Cash';

  final int spentMinor;
  final int incomeMinor;
  final int savedMinor;
  final int previousSpentMinor;
  final int previousIncomeMinor;
  final List<AccountTotal> accounts;

  double? get spentChange =>
      MonthAnalytics.changePercent(spentMinor, previousSpentMinor);
  double? get incomeChange =>
      MonthAnalytics.changePercent(incomeMinor, previousIncomeMinor);
  final double? savingsRate;
  final List<Insight> insights;
  final List<NamedCategoryTotal> categories;
  final List<NamedCategoryComparison> comparison;
  final List<MonthPoint> trend;
  final List<DailyPoint> daily;
  final List<WeekdayPoint> weekdays;
  final BudgetAnalytics? budget;
  final Map<String, String> categoryNames;

  String nameOf(String? id) => categoryNames[id] ?? CategorySuggestion.other;

  @override
  List<Object?> get props => [
    spentMinor,
    incomeMinor,
    savedMinor,
    previousSpentMinor,
    previousIncomeMinor,
    accounts,
    savingsRate,
    insights,
    categories,
    comparison,
    trend,
    daily,
    weekdays,
    budget,
  ];
}
