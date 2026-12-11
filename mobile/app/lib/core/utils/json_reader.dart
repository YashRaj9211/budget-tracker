import 'package:flutter_app/core/domain/money.dart';
import 'package:flutter_app/core/error/exceptions.dart';

/// Reads API JSON defensively: optional fields fall back, required ones
/// throw [ParsingException]. `null` lists count as empty.
abstract final class JsonReader {
  static Map<String, dynamic> map(Object? value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    throw const ParsingException();
  }

  static Map<String, dynamic>? optionalMap(Object? value) =>
      value is Map<String, dynamic> ? value : null;

  static List<Map<String, dynamic>> mapList(Object? value) {
    if (value == null) {
      return const [];
    }
    if (value is! List) {
      throw const ParsingException();
    }
    return [for (final item in value) map(item)];
  }

  static String id(Object? value) {
    if (value is String && value.isNotEmpty) {
      return value;
    }
    throw const ParsingException();
  }

  static String string(Object? value) => value is String ? value : '';

  static String? optionalString(Object? value) {
    final text = value is String ? value.trim() : '';
    return text.isEmpty ? null : text;
  }

  static bool boolean(Object? value, {bool fallback = false}) =>
      value is bool ? value : fallback;

  static DateTime dateTime(Object? value) {
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) {
        return parsed.toUtc();
      }
    }
    throw const ParsingException();
  }

  /// Decimal string (`"33.3"`) or number → paise.
  static int paise(Object? value) {
    if (value is String) {
      try {
        return Money.parsePaise(value);
      } on FormatException {
        throw const ParsingException();
      }
    }
    if (value is num) {
      return Money.fromRupees(value);
    }
    throw const ParsingException();
  }

  static int? optionalPaise(Object? value) =>
      value == null ? null : paise(value);
}
