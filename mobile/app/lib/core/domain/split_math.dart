import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/domain/entities/expense_entity.dart';
import 'package:flutter_app/core/domain/money.dart';

/// Why a split cannot be saved. Each maps to one localized message.
enum SplitProblem {
  amountMissing,
  nobodySelected,
  exactMissing,
  exactUnderAssigned,
  exactOverAssigned,
  percentMissing,
  percentNotHundred,
  sharesNotPositive,
  tooSmall,
}

/// Result of [SplitMath.calculate]: the shares, or the problem.
final class SplitCalculation extends Equatable {
  const SplitCalculation.success(this.shares)
    : problem = null,
      differenceMinor = 0,
      percentTotalBasisPoints = 0;

  const SplitCalculation.failure(
    SplitProblem this.problem, {
    this.differenceMinor = 0,
    this.percentTotalBasisPoints = 0,
  }) : shares = const {};

  /// Paise per user, in participant order.
  final Map<String, int> shares;
  final SplitProblem? problem;

  /// For exact amounts: how much is still to assign, or too much.
  final int differenceMinor;

  /// For percentages: what they add up to (9000 = 90%).
  final int percentTotalBasisPoints;

  bool get isValid => problem == null;

  @override
  List<Object?> get props => [
    shares,
    problem,
    differenceMinor,
    percentTotalBasisPoints,
  ];
}

/// Split arithmetic in paise (`04-domain-rules.md`, `web/src/utils/splitMath.ts`).
abstract final class SplitMath {
  /// Inputs for percent and shares are scaled by 100 so they stay integers.
  static const int scale = 100;
  static const int fullPercent = 100 * scale;
  static const int defaultShares = 1;

  /// Gives each weight `floor(total × weight / sum)`, then hands the leftover
  /// paise one at a time to the largest remainders; ties go to the earlier
  /// person.
  static List<int> distribute(int total, List<int> weights) {
    final sum = weights.fold<int>(0, (acc, weight) => acc + weight);
    if (sum <= 0 || weights.isEmpty) {
      return List<int>.filled(weights.length, 0);
    }
    final base = <int>[];
    final remainders = <int>[];
    for (final weight in weights) {
      final product = total * weight;
      base.add(product ~/ sum);
      remainders.add(product % sum);
    }
    var leftover = total - base.fold<int>(0, (acc, value) => acc + value);
    final order = List<int>.generate(weights.length, (index) => index)
      ..sort((a, b) {
        final byRemainder = remainders[b].compareTo(remainders[a]);
        return byRemainder != 0 ? byRemainder : a.compareTo(b);
      });
    for (final index in order) {
      if (leftover <= 0) {
        break;
      }
      base[index] += 1;
      leftover -= 1;
    }
    return base;
  }

  /// "33.33" → 3333, "1.5" → 150. Null when blank or not a number.
  static int? parseScaled(String value) {
    final text = value.trim();
    if (text.isEmpty) {
      return null;
    }
    try {
      return Money.parsePaise(text);
    } on FormatException {
      return null;
    }
  }

  /// The value for the one blank field when exactly one of at least two is
  /// blank: what is left of [target]. Null when nothing is left or the rule
  /// does not apply.
  static int? fillLast({
    required List<String> participantIds,
    required Map<String, String> inputs,
    required int target,
    required String userId,
  }) {
    if (participantIds.length < 2) {
      return null;
    }
    final blanks = participantIds
        .where((id) => (inputs[id] ?? '').trim().isEmpty)
        .toList();
    if (blanks.length != 1 || blanks.first != userId) {
      return null;
    }
    var used = 0;
    for (final id in participantIds) {
      if (id == userId) {
        continue;
      }
      final value = parseScaled(inputs[id] ?? '');
      if (value == null) {
        return null;
      }
      used += value;
    }
    final left = target - used;
    return left > 0 ? left : null;
  }

  /// Shares per participant for [type]. [inputs] holds the typed text per
  /// user (rupees for exact, percent for percentage, count for shares).
  static SplitCalculation calculate({
    required int totalMinor,
    required SplitType type,
    required List<String> participantIds,
    Map<String, String> inputs = const {},
  }) {
    if (totalMinor <= 0) {
      return const SplitCalculation.failure(SplitProblem.amountMissing);
    }
    if (participantIds.isEmpty) {
      return const SplitCalculation.failure(SplitProblem.nobodySelected);
    }
    final List<int> amounts;
    switch (type) {
      case SplitType.equal:
        amounts = distribute(
          totalMinor,
          List<int>.filled(participantIds.length, 1),
        );
      case SplitType.exact:
        final values = _values(participantIds, inputs, totalMinor);
        if (values == null) {
          return const SplitCalculation.failure(SplitProblem.exactMissing);
        }
        final sum = values.fold<int>(0, (acc, value) => acc + value);
        if (sum < totalMinor) {
          return SplitCalculation.failure(
            SplitProblem.exactUnderAssigned,
            differenceMinor: totalMinor - sum,
          );
        }
        if (sum > totalMinor) {
          return SplitCalculation.failure(
            SplitProblem.exactOverAssigned,
            differenceMinor: sum - totalMinor,
          );
        }
        amounts = values;
      case SplitType.percentage:
        final values = _values(participantIds, inputs, fullPercent);
        if (values == null) {
          return const SplitCalculation.failure(SplitProblem.percentMissing);
        }
        final sum = values.fold<int>(0, (acc, value) => acc + value);
        if (sum != fullPercent) {
          return SplitCalculation.failure(
            SplitProblem.percentNotHundred,
            percentTotalBasisPoints: sum,
          );
        }
        amounts = distribute(totalMinor, values);
      case SplitType.shares:
        final values = [
          for (final id in participantIds)
            (inputs[id] ?? '').trim().isEmpty
                ? defaultShares * scale
                : parseScaled(inputs[id] ?? ''),
        ];
        if (values.any((value) => value == null || value <= 0)) {
          return const SplitCalculation.failure(SplitProblem.sharesNotPositive);
        }
        amounts = distribute(totalMinor, values.whereType<int>().toList());
    }
    if (amounts.any((amount) => amount <= 0)) {
      return const SplitCalculation.failure(SplitProblem.tooSmall);
    }
    return SplitCalculation.success({
      for (var index = 0; index < participantIds.length; index++)
        participantIds[index]: amounts[index],
    });
  }

  /// Typed values, with the last blank filled in; null if any is missing.
  static List<int>? _values(
    List<String> participantIds,
    Map<String, String> inputs,
    int target,
  ) {
    final values = <int>[];
    for (final id in participantIds) {
      final typed = parseScaled(inputs[id] ?? '');
      final value =
          typed ??
          fillLast(
            participantIds: participantIds,
            inputs: inputs,
            target: target,
            userId: id,
          );
      if (value == null) {
        return null;
      }
      values.add(value);
    }
    return values;
  }
}
