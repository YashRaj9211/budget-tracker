import 'package:flutter_app/core/domain/money.dart';

/// The amount box accepts plain numbers and simple sums such as
/// `120+45*2` (port of `web/src/utils/amountExpression.ts`).
abstract final class AmountExpression {
  static final RegExp _operator = RegExp(r'[+\-*/]');
  static final RegExp _ignored = RegExp(r'[,\s₹]');
  static final RegExp _trailingOperators = RegExp(r'[+\-*/]+$');
  static final RegExp _trailingOperatorsAndSpace = RegExp(r'[+\-*/\s]+$');
  static final RegExp _valid = RegExp(
    r'^(\d+\.?\d*|\.\d+)([+\-*/](\d+\.?\d*|\.\d+))*$',
  );

  static const String plus = '+';
  static const String minus = '-';
  static const String times = '*';
  static const String divide = '/';

  /// True when the text is a sum ("120+45") rather than a plain number.
  static bool isExpression(String text) => _operator.hasMatch(text);

  /// The result in paise, or null unless it is a positive amount.
  /// An unfinished sum ("120+45+") counts what is there so far. `×` and `÷`
  /// bind tighter than `+` and `−`.
  static int? evaluate(String text) {
    final clean = text
        .replaceAll(_ignored, '')
        .replaceAll(_trailingOperators, '');
    if (!_valid.hasMatch(clean)) {
      return null;
    }
    final numbers = clean.split(_operator).map(double.parse).toList();
    final operators = _operator
        .allMatches(clean)
        .map((match) => match.group(0) ?? plus)
        .toList();

    final terms = <double>[numbers.first];
    for (var index = 0; index < operators.length; index++) {
      final value = numbers[index + 1];
      switch (operators[index]) {
        case times:
          terms.last *= value;
        case divide:
          terms.last /= value;
        case minus:
          terms.add(-value);
        default:
          terms.add(value);
      }
    }
    final total = terms.fold<double>(0, (sum, term) => sum + term);
    if (!total.isFinite) {
      return null;
    }
    final paise = (total * Money.paisePerRupee).round();
    return paise > 0 && paise <= Money.maxPaise ? paise : null;
  }

  /// Adds an operator to the end, replacing one that is already there.
  static String appendOperator(String text, String operator) {
    final base = text.replaceAll(_trailingOperatorsAndSpace, '');
    return base.isEmpty ? text : '$base$operator';
  }
}
