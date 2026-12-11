import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/error/failures.dart';
import 'package:flutter_app/features/home/domain/entities/home_data.dart';
import 'package:flutter_app/features/home/domain/entities/home_overview.dart';

enum HomeStatus { initial, loading, loaded, empty, failure }

final class HomeState extends Equatable {
  const HomeState({
    required this.month,
    required this.today,
    this.status = HomeStatus.initial,
    this.userId = '',
    this.data,
    this.overview,
    this.showBudgetOnly = false,
    this.isRefreshing = false,
    this.failure,
  });

  factory HomeState.initial(CalendarDate today) =>
      HomeState(month: today.yearMonth, today: today);

  final HomeStatus status;
  final String userId;
  final YearMonth month;
  final CalendarDate today;
  final HomeData? data;
  final HomeOverview? overview;
  final bool showBudgetOnly;
  final bool isRefreshing;

  /// The last refresh failed. Shown full-screen only when nothing is saved.
  final Failure? failure;

  bool get hasSavedData => (data?.expenses.isNotEmpty ?? false);

  HomeState copyWith({
    HomeStatus? status,
    String? userId,
    YearMonth? month,
    CalendarDate? today,
    HomeData? data,
    HomeOverview? overview,
    bool? showBudgetOnly,
    bool? isRefreshing,
    Failure? failure,
    bool clearFailure = false,
  }) => HomeState(
    status: status ?? this.status,
    userId: userId ?? this.userId,
    month: month ?? this.month,
    today: today ?? this.today,
    data: data ?? this.data,
    overview: overview ?? this.overview,
    showBudgetOnly: showBudgetOnly ?? this.showBudgetOnly,
    isRefreshing: isRefreshing ?? this.isRefreshing,
    failure: clearFailure ? null : failure ?? this.failure,
  );

  @override
  List<Object?> get props => [
    status,
    userId,
    month,
    today,
    data,
    overview,
    showBudgetOnly,
    isRefreshing,
    failure,
  ];
}
