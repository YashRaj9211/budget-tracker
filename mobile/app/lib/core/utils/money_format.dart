import 'package:intl/intl.dart';

import 'package:flutter_app/core/domain/money.dart';

/// Rupee display with Indian grouping (`04-domain-rules.md`, "Money").
abstract final class MoneyFormat {
  static const String _locale = 'en_IN';
  static const String symbol = '₹';
  static const String _minus = '-';
  static const String _plus = '+';
  static const int _thousand = 1000;
  static const int _lakh = 100000;
  static const int _crore = 10000000;

  static final NumberFormat _upToTwo = NumberFormat('#,##,##0.##', _locale);
  static final NumberFormat _two = NumberFormat('#,##,##0.00', _locale);
  static final NumberFormat _whole = NumberFormat('#,##,##0', _locale);
  static final NumberFormat _short = NumberFormat('0.#', _locale);

  static double _rupees(int paise) => paise.abs() / Money.paisePerRupee;

  static String _sign(int paise) => paise < 0 ? _minus : '';

  /// Lists and details: `₹1,23,456`, `₹33.34`.
  static String amount(int paise) =>
      '${_sign(paise)}$symbol${_upToTwo.format(_rupees(paise))}';

  /// Debts and balances: always 2 decimals, `₹33.30`.
  static String exact(int paise) =>
      '${_sign(paise)}$symbol${_two.format(_rupees(paise))}';

  /// Summary cards and charts: `₹1,235`.
  static String rounded(int paise) =>
      '${_sign(paise)}$symbol${_whole.format(_rupees(paise).round())}';

  /// Chart axes: `₹1.2k`, `₹3.4L`, `₹1.1Cr`.
  static String short(int paise) {
    final rupees = _rupees(paise);
    final text = rupees >= _crore
        ? '${_short.format(rupees / _crore)}Cr'
        : rupees >= _lakh
        ? '${_short.format(rupees / _lakh)}L'
        : rupees >= _thousand
        ? '${_short.format(rupees / _thousand)}k'
        : _whole.format(rupees.round());
    return '${_sign(paise)}$symbol$text';
  }

  /// `+₹500` / `-₹120.5` for feed rows.
  static String signed(int paise, {required bool positive}) =>
      '${positive ? _plus : _minus}$symbol${_upToTwo.format(_rupees(paise))}';

  /// Plain number for an input field: `1234.5`.
  static String editable(int paise) =>
      _upToTwo.format(_rupees(paise)).replaceAll(',', '');
}
