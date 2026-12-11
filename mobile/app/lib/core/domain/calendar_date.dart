import 'package:equatable/equatable.dart';

/// A day with no time or time zone: expense, budget start and end dates.
///
/// The API sends these as UTC midnight. They are read with their UTC
/// year/month/day and never converted to local time, so 9 December stays
/// 9 December in every time zone.
final class CalendarDate extends Equatable implements Comparable<CalendarDate> {
  const CalendarDate(this.year, this.month, this.day);

  /// The calendar day of [value] in UTC.
  factory CalendarDate.fromUtc(DateTime value) {
    final utc = value.toUtc();
    return CalendarDate(utc.year, utc.month, utc.day);
  }

  /// Parses an API timestamp such as `2026-12-09T00:00:00Z`.
  factory CalendarDate.parse(String value) =>
      CalendarDate.fromUtc(DateTime.parse(value));

  /// The phone's local date.
  factory CalendarDate.today([DateTime? now]) {
    final local = (now ?? DateTime.now()).toLocal();
    return CalendarDate(local.year, local.month, local.day);
  }

  final int year;
  final int month;
  final int day;

  /// UTC midnight of this day; also the stored form in Drift.
  DateTime get utcMidnight => DateTime.utc(year, month, day);

  /// `2026-12-09T00:00:00.000Z`, the expense date format of the API.
  String toApiTimestamp() => utcMidnight.toIso8601String();

  /// `2026-12-09`, the budget date format of the API.
  String toApiDate() =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';

  CalendarDate addDays(int days) =>
      CalendarDate.fromUtc(utcMidnight.add(Duration(days: days)));

  /// Whole days from [other] to this date (positive when this is later).
  int daysSince(CalendarDate other) =>
      utcMidnight.difference(other.utcMidnight).inDays;

  bool isBefore(CalendarDate other) => compareTo(other) < 0;

  bool isAfter(CalendarDate other) => compareTo(other) > 0;

  /// Inclusive range check.
  bool isWithin(CalendarDate start, CalendarDate end) =>
      !isBefore(start) && !isAfter(end);

  /// ISO weekday: Monday = 1 … Sunday = 7.
  int get weekday => utcMidnight.weekday;

  YearMonth get yearMonth => YearMonth(year, month);

  @override
  int compareTo(CalendarDate other) => utcMidnight.compareTo(other.utcMidnight);

  @override
  List<Object?> get props => [year, month, day];

  @override
  String toString() => toApiDate();
}

/// A calendar month, for the month switchers and monthly totals.
final class YearMonth extends Equatable implements Comparable<YearMonth> {
  const YearMonth(this.year, this.month);

  factory YearMonth.current([DateTime? now]) =>
      CalendarDate.today(now).yearMonth;

  /// Parses `2026-12`.
  factory YearMonth.parse(String value) {
    final parts = value.split('-');
    if (parts.length != 2) {
      throw FormatException('Bad month', value);
    }
    return YearMonth(int.parse(parts[0]), int.parse(parts[1]));
  }

  static const int _monthsPerYear = 12;

  final int year;
  final int month;

  CalendarDate get firstDay => CalendarDate(year, month, 1);

  CalendarDate get lastDay =>
      CalendarDate.fromUtc(DateTime.utc(year, month + 1, 0));

  int get dayCount => lastDay.day;

  YearMonth addMonths(int months) {
    final index = year * _monthsPerYear + (month - 1) + months;
    return YearMonth(index ~/ _monthsPerYear, index % _monthsPerYear + 1);
  }

  bool contains(CalendarDate date) => date.year == year && date.month == month;

  /// `2026-12`.
  String toApiString() =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}';

  @override
  int compareTo(YearMonth other) =>
      (year * _monthsPerYear + month) -
      (other.year * _monthsPerYear + other.month);

  @override
  List<Object?> get props => [year, month];
}
