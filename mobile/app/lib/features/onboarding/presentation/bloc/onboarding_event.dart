import 'package:equatable/equatable.dart';

import 'package:flutter_app/features/onboarding/domain/entities/onboarding_practice.dart';

sealed class OnboardingEvent extends Equatable {
  const OnboardingEvent();

  @override
  List<Object?> get props => const [];
}

/// Reads what this phone remembers from an earlier visit.
final class LoadOnboarding extends OnboardingEvent {
  const LoadOnboarding();
}

final class ShowNextStep extends OnboardingEvent {
  const ShowNextStep();
}

final class ShowPreviousStep extends OnboardingEvent {
  const ShowPreviousStep();
}

/// "Change the amount" on the last step.
final class ReturnToBudgetStep extends OnboardingEvent {
  const ReturnToBudgetStep();
}

final class ChangeStarterAmount extends OnboardingEvent {
  const ChangeStarterAmount(this.amountMinor);

  final int amountMinor;

  @override
  List<Object?> get props => [amountMinor];
}

/// Keeps the amount for the account and moves on.
final class ConfirmStarterAmount extends OnboardingEvent {
  const ConfirmStarterAmount();
}

final class TogglePurchase extends OnboardingEvent {
  const TogglePurchase(this.purchase);

  final PracticePurchase purchase;

  @override
  List<Object?> get props => [purchase];
}

final class ToggleDinnerFriend extends OnboardingEvent {
  const ToggleDinnerFriend(this.friend);

  final DinnerFriend friend;

  @override
  List<Object?> get props => [friend];
}

/// The user went on to sign up or sign in.
final class LeaveOnboarding extends OnboardingEvent {
  const LeaveOnboarding();
}
