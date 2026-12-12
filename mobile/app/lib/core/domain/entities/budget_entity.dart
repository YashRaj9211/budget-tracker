import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/entities/sync_state.dart';

/// A spending limit for a date range. The ID is a UUID made on the phone;
/// the server keeps it.
final class BudgetEntity extends Equatable {
  const BudgetEntity({
    required this.id,
    required this.amountMinor,
    required this.startDate,
    required this.endDate,
    this.alertThreshold = defaultAlertThreshold,
    this.currency = 'INR',
    this.syncState = SyncState.synced,
    this.syncError,
  });

  final String id;
  final int amountMinor;
  final String currency;
  final CalendarDate startDate;
  final CalendarDate endDate;

  /// Percent of the limit at which the user wants a warning.
  final int alertThreshold;

  static const int defaultAlertThreshold = 80;
  final SyncState syncState;
  final String? syncError;

  bool covers(CalendarDate date) => date.isWithin(startDate, endDate);

  int get totalDays => endDate.daysSince(startDate) + 1;

  @override
  List<Object?> get props => [
    id,
    amountMinor,
    currency,
    startDate,
    endDate,
    alertThreshold,
    syncState,
    syncError,
  ];
}
