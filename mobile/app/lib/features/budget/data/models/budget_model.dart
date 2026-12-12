import 'package:drift/drift.dart';

import 'package:flutter_app/core/database/app_database.dart';
import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/entities/budget_entity.dart';
import 'package:flutter_app/core/domain/money.dart';
import 'package:flutter_app/core/utils/json_reader.dart';

class BudgetModel {
  const BudgetModel({
    required this.id,
    required this.amountMinor,
    required this.period,
    required this.startDate,
    required this.endDate,
    this.alertThreshold = BudgetEntity.defaultAlertThreshold,
  });

  factory BudgetModel.fromJson(Map<String, dynamic> json) => BudgetModel(
    id: JsonReader.id(json[_id]),
    amountMinor: JsonReader.paise(json[_amount]),
    period: JsonReader.optionalString(json[_period]) ?? monthly,
    startDate: CalendarDate.fromUtc(JsonReader.dateTime(json[_startDate])),
    endDate: CalendarDate.fromUtc(JsonReader.dateTime(json[_endDate])),
    alertThreshold: switch (json[_alertThreshold]) {
      final int value when value > 0 => value,
      _ => BudgetEntity.defaultAlertThreshold,
    },
  );

  static const String monthly = 'MONTHLY';
  static const String _id = 'id';
  static const String _amount = 'amount';
  static const String _period = 'period';
  static const String _startDate = 'startDate';
  static const String _endDate = 'endDate';
  static const String _alertThreshold = 'alertThreshold';

  final String id;
  final int amountMinor;
  final String period;
  final CalendarDate startDate;
  final CalendarDate endDate;
  final int alertThreshold;

  /// `POST /budgets` body; dates as `YYYY-MM-DD`.
  Map<String, Object?> toRequestJson() => {
    _id: id,
    _amount: Money.toApiAmount(amountMinor),
    _startDate: startDate.toApiDate(),
    _endDate: endDate.toApiDate(),
    _alertThreshold: alertThreshold,
  };

  BudgetsCompanion toCompanion({required String syncStatus}) =>
      BudgetsCompanion.insert(
        id: id,
        amountMinor: amountMinor,
        currencyCode: Money.defaultCurrency,
        period: Value(period),
        startDate: startDate.utcMidnight,
        endDate: endDate.utcMidnight,
        alertThreshold: Value(alertThreshold),
        updatedAt: DateTime.now().toUtc(),
        syncStatus: Value(syncStatus),
        syncError: const Value(null),
        isDeleted: const Value(false),
      );
}
