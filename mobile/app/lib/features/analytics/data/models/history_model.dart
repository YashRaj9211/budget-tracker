import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/money.dart';
import 'package:flutter_app/core/utils/json_reader.dart';
import 'package:flutter_app/features/analytics/domain/entities/history_entity.dart';

/// Parses `/dashboard/analytics`, whose amounts are rupee numbers.
abstract final class HistoryModel {
  static int _minor(Object? value) =>
      value is num ? (value * Money.paisePerRupee).round() : 0;

  static HistoryEntity fromJson(Object? json) {
    final map = JsonReader.map(json);
    final months = map['months'];
    return HistoryEntity(
      months: months is int ? months : 0,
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
