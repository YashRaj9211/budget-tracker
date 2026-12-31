import 'dart:math' as math;

import 'package:flutter_app/core/domain/calendar_date.dart';

/// Rules of the budget made in the intro (`web/src/utils/onboarding.ts`).
abstract final class StarterBudget {
  /// The same default length as the budget form.
  static const int days = 30;
  static const int defaultAmountMinor = 1500000;
  static const int maxAmountMinor = 1000000000;

  /// Slider stops: small steps for small budgets, bigger ones further up.
  static final List<int> stopsMinor = List.unmodifiable([
    ..._range(100000, 1000000, 50000),
    ..._range(1000000, 3000000, 100000),
    ..._range(3000000, 5000000, 250000),
    ..._range(5000000, 10000000, 500000),
    10000000,
  ]);

  static Iterable<int> _range(int from, int to, int step) sync* {
    for (var value = from; value < to; value += step) {
      yield value;
    }
  }

  /// The slider stop closest to a typed amount.
  static int nearestStop(int amountMinor) {
    var best = 0;
    for (var i = 1; i < stopsMinor.length; i++) {
      final gap = (stopsMinor[i] - amountMinor).abs();
      if (gap < (stopsMinor[best] - amountMinor).abs()) {
        best = i;
      }
    }
    return best;
  }

  static CalendarDate endDate(CalendarDate start) => start.addDays(days - 1);

  /// Allowance of the first day.
  static int perDayMinor(int amountMinor) => amountMinor ~/ days;

  /// Allowance of the second day after spending [spentMinor] on the first,
  /// the same rolling rule as `BudgetMath.card`.
  static int nextDayMinor(int amountMinor, int spentMinor) =>
      math.max(0, amountMinor - spentMinor) ~/ (days - 1);
}
