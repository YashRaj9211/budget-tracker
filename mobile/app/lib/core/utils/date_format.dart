import 'package:intl/intl.dart';

import 'package:flutter_app/core/domain/calendar_date.dart';

/// Date display, matching `web/src/utils/date.ts`.
abstract final class AppDateFormat {
  static final DateFormat _display = DateFormat('dd MMM yyyy');
  static final DateFormat _month = DateFormat('MMMM yyyy');
  static final DateFormat _monthShort = DateFormat('MMM');
  static final DateFormat _monthYearShort = DateFormat('MMM yyyy');
  static final DateFormat _dayName = DateFormat('EEE');
  static final DateFormat _time = DateFormat('h:mm a');
  static final DateFormat _dayMonth = DateFormat('d MMM');
  static final DateFormat _long = DateFormat('EEEE, d MMMM yyyy');

  static DateTime _noon(CalendarDate date) =>
      DateTime(date.year, date.month, date.day, 12);

  /// `09 Dec 2026`.
  static String display(CalendarDate date) => _display.format(_noon(date));

  /// `9 Dec`.
  static String dayMonth(CalendarDate date) => _dayMonth.format(_noon(date));

  /// `Wednesday, 9 December 2026`.
  static String long(CalendarDate date) => _long.format(_noon(date));

  /// `Wed`.
  static String dayName(CalendarDate date) => _dayName.format(_noon(date));

  /// `December 2026`.
  static String month(YearMonth month) =>
      _month.format(DateTime(month.year, month.month));

  /// `Dec`.
  static String monthShort(YearMonth month) =>
      _monthShort.format(DateTime(month.year, month.month));

  /// `Dec 2026`.
  static String monthYearShort(YearMonth month) =>
      _monthYearShort.format(DateTime(month.year, month.month));

  /// Weekday name for ISO weekday 1–7 (`Mon`).
  static String weekday(int isoWeekday) =>
      _dayName.format(DateTime(2024, 1, isoWeekday));

  /// An instant in local time: `2:05 PM`.
  static String time(DateTime instant) => _time.format(instant.toLocal());
}
