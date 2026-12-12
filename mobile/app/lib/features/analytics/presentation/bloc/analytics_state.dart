import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/features/analytics/domain/entities/analytics_overview.dart';
import 'package:flutter_app/features/analytics/presentation/bloc/analytics_event.dart';
import 'package:flutter_app/features/home/domain/entities/home_data.dart';

enum AnalyticsStatus { initial, loading, loaded, failure }

final class AnalyticsState extends Equatable {
  const AnalyticsState({
    required this.month,
    required this.today,
    this.status = AnalyticsStatus.initial,
    this.tab = AnalyticsTab.overview,
    this.source,
    this.userId = '',
    this.data,
    this.overview,
  });

  factory AnalyticsState.initial(CalendarDate today) =>
      AnalyticsState(month: today.yearMonth, today: today);

  final AnalyticsStatus status;
  final AnalyticsTab tab;

  /// Null until the user picks one: then it follows [activeSource].
  final AnalyticsSource? source;
  final YearMonth month;
  final CalendarDate today;
  final String userId;
  final HomeData? data;
  final AnalyticsOverview? overview;

  /// The web opens on this device's records when there are any.
  AnalyticsSource get activeSource =>
      source ??
      ((data?.expenses.isNotEmpty ?? false)
          ? AnalyticsSource.device
          : AnalyticsSource.account);

  AnalyticsState copyWith({
    AnalyticsStatus? status,
    AnalyticsTab? tab,
    AnalyticsSource? source,
    YearMonth? month,
    CalendarDate? today,
    String? userId,
    HomeData? data,
    AnalyticsOverview? overview,
  }) => AnalyticsState(
    status: status ?? this.status,
    tab: tab ?? this.tab,
    source: source ?? this.source,
    month: month ?? this.month,
    today: today ?? this.today,
    userId: userId ?? this.userId,
    data: data ?? this.data,
    overview: overview ?? this.overview,
  );

  @override
  List<Object?> get props => [
    status,
    tab,
    source,
    month,
    today,
    userId,
    data,
    overview,
  ];
}
