import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/money.dart';
import 'package:flutter_app/core/utils/json_reader.dart';
import 'package:flutter_app/features/analytics/domain/entities/history_entity.dart';

/// Parses `/dashboard/analytics`, whose amounts are rupee numbers.
abstract final class HistoryModel {
  static int _minor(Object? value) =>
      value is num ? (value * Money.paisePerRupee).round() : 0;

  static const int _hexDigits = 6;
  static const int _hexRadix = 16;
  static const int _opaque = 0xFF000000;

  /// `#rrggbb` → opaque ARGB; anything else → null.
  static int? _color(Object? value) {
    if (value is! String) {
      return null;
    }
    final hex = value.startsWith('#') ? value.substring(1) : value;
    if (hex.length != _hexDigits) {
      return null;
    }
    final rgb = int.tryParse(hex, radix: _hexRadix);
    return rgb == null ? null : _opaque | rgb;
  }

  static HistoryEntity fromJson(Object? json) {
    final map = JsonReader.map(json);
    final comparison = JsonReader.map(map['comparison']);
    final change = comparison['changePercent'];
    final months = map['months'];
    return HistoryEntity(
      months: months is int ? months : 0,
      lastMonthMinor: _minor(comparison['lastMonth']),
      changePercent: change is num ? change.toDouble() : 0,
      trend: [
        for (final row in JsonReader.mapList(map['trend']))
          HistoryMonth(
            month: YearMonth.parse(JsonReader.string(row['month'])),
            label: JsonReader.string(row['label']),
            personalMinor: _minor(row['personal']),
            sharedMinor: _minor(row['shared']),
            lentMinor: _minor(row['lent']),
            incomeMinor: _minor(row['income']),
            spentMinor: _minor(row['spent']),
          ),
      ],
      categories: [
        for (final row in JsonReader.mapList(map['categories']))
          HistoryCategory(
            name: JsonReader.string(row['name']),
            amountMinor: _minor(row['amount']),
            colorValue: _color(row['color']),
          ),
      ],
      groups: [
        for (final row in JsonReader.mapList(map['groups']))
          HistoryGroup(
            name: JsonReader.string(row['name']),
            shareMinor: _minor(row['amount']),
            totalMinor: _minor(row['total']),
          ),
      ],
    );
  }
}
