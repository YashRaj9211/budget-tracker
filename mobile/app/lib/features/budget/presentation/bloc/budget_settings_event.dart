import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/domain/calendar_date.dart';

enum BudgetPreset { thisMonth, next30, next14, next7 }

sealed class BudgetSettingsEvent extends Equatable {
  const BudgetSettingsEvent();

  @override
  List<Object?> get props => const [];
}

final class WatchBudgetSettings extends BudgetSettingsEvent {
  const WatchBudgetSettings({required this.userId, required this.today});

  final String userId;
  final CalendarDate today;

  @override
  List<Object?> get props => [userId, today];
}

final class ApplyBudgetPreset extends BudgetSettingsEvent {
  const ApplyBudgetPreset(this.preset);

  final BudgetPreset preset;

  @override
  List<Object?> get props => [preset];
}

/// Changing the start also moves the end to 29 days later.
final class ChangeBudgetStart extends BudgetSettingsEvent {
  const ChangeBudgetStart(this.date);

  final CalendarDate date;

  @override
  List<Object?> get props => [date];
}

final class ChangeBudgetEnd extends BudgetSettingsEvent {
  const ChangeBudgetEnd(this.date);

  final CalendarDate date;

  @override
  List<Object?> get props => [date];
}

final class ChangeBudgetLimit extends BudgetSettingsEvent {
  const ChangeBudgetLimit(this.text);

  final String text;

  @override
  List<Object?> get props => [text];
}

final class SaveBudget extends BudgetSettingsEvent {
  const SaveBudget();
}

final class RemoveBudget extends BudgetSettingsEvent {
  const RemoveBudget(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}
