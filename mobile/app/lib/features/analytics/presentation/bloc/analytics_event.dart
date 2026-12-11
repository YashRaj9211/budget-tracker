import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/domain/calendar_date.dart';

enum AnalyticsTab { overview, trends, budget, history }

sealed class AnalyticsEvent extends Equatable {
  const AnalyticsEvent();

  @override
  List<Object?> get props => const [];
}

final class WatchAnalytics extends AnalyticsEvent {
  const WatchAnalytics({required this.userId, required this.today});

  final String userId;
  final CalendarDate today;

  @override
  List<Object?> get props => [userId, today];
}

final class ChangeAnalyticsMonth extends AnalyticsEvent {
  const ChangeAnalyticsMonth(this.offset);

  final int offset;

  @override
  List<Object?> get props => [offset];
}

final class SelectAnalyticsTab extends AnalyticsEvent {
  const SelectAnalyticsTab(this.tab);

  final AnalyticsTab tab;

  @override
  List<Object?> get props => [tab];
}
