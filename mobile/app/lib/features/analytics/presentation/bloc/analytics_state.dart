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
    this.userId = '',
    this.data,
    this.overview,
  });

  factory AnalyticsState.initial(CalendarDate today) =>
      AnalyticsState(month: today.yearMonth, today: today);

  final AnalyticsStatus status;
  final AnalyticsTab tab;
  final YearMonth month;
  final CalendarDate today;
  final String userId;
  final HomeData? data;
  final AnalyticsOverview? overview;

  AnalyticsState copyWith({
    AnalyticsStatus? status,
    AnalyticsTab? tab,
    YearMonth? month,
    CalendarDate? today,
    String? userId,
    HomeData? data,
    AnalyticsOverview? overview,
  }) => AnalyticsState(
    status: status ?? this.status,
    tab: tab ?? this.tab,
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
    month,
    today,
    userId,
    data,
    overview,
  ];
}
