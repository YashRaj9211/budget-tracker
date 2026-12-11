import 'dart:async';

import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/domain/calendar_date.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => const [];
}

/// Starts watching the local data for [userId].
final class WatchHome extends HomeEvent {
  const WatchHome({required this.userId, required this.today});

  final String userId;
  final CalendarDate today;

  @override
  List<Object?> get props => [userId, today];
}

/// [offset] months forward (negative = back).
final class ChangeMonth extends HomeEvent {
  const ChangeMonth(this.offset);

  final int offset;

  @override
  List<Object?> get props => [offset];
}

final class ToggleBudgetFilter extends HomeEvent {
  const ToggleBudgetFilter();
}

final class ShowAllTransactions extends HomeEvent {
  const ShowAllTransactions();
}

/// Pull-to-refresh or Retry. [completer] finishes when the reload ends.
final class RefreshHome extends HomeEvent {
  RefreshHome({Completer<void>? completer})
    : completer = completer ?? Completer<void>();

  final Completer<void> completer;

  @override
  List<Object?> get props => [completer];
}

/// The date changed (midnight, or the app came back to the foreground).
final class UpdateToday extends HomeEvent {
  const UpdateToday(this.today);

  final CalendarDate today;

  @override
  List<Object?> get props => [today];
}

/// Removes the expense with [id] (the row's inline delete button).
final class DeleteHomeExpense extends HomeEvent {
  const DeleteHomeExpense(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}
