import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/domain/calendar_date.dart';

final class HistoryMonth extends Equatable {
  const HistoryMonth({
    required this.month,
    required this.label,
    required this.personalMinor,
    required this.sharedMinor,
    required this.lentMinor,
    required this.incomeMinor,
    required this.spentMinor,
  });

  final YearMonth month;
  final String label;
  final int personalMinor;
  final int sharedMinor;

  /// Paid for others.
  final int lentMinor;
  final int incomeMinor;
  final int spentMinor;

  @override
  List<Object?> get props => [
    month,
    label,
    personalMinor,
    sharedMinor,
    lentMinor,
    incomeMinor,
    spentMinor,
  ];
}

final class HistoryCategory extends Equatable {
  const HistoryCategory({required this.name, required this.amountMinor});

  final String name;
  final int amountMinor;

  @override
  List<Object?> get props => [name, amountMinor];
}

final class HistoryGroup extends Equatable {
  const HistoryGroup({
    required this.name,
    required this.shareMinor,
    required this.totalMinor,
  });

  final String name;
  final int shareMinor;
  final int totalMinor;

  @override
  List<Object?> get props => [name, shareMinor, totalMinor];
}

/// `GET /dashboard/analytics`.
final class HistoryEntity extends Equatable {
  const HistoryEntity({
    required this.months,
    required this.trend,
    required this.categories,
    required this.groups,
  });

  final int months;
  final List<HistoryMonth> trend;
  final List<HistoryCategory> categories;
  final List<HistoryGroup> groups;

  int get totalSpentMinor =>
      trend.fold(0, (sum, month) => sum + month.spentMinor);

  @override
  List<Object?> get props => [months, trend, categories, groups];
}
