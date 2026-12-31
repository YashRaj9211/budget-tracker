import 'package:equatable/equatable.dart';

import 'package:flutter_app/features/onboarding/domain/entities/onboarding_practice.dart';
import 'package:flutter_app/features/onboarding/domain/starter_budget.dart';

enum OnboardingStatus { initial, loaded }

final class OnboardingState extends Equatable {
  const OnboardingState({
    this.status = OnboardingStatus.initial,
    this.step = OnboardingStep.welcome,
    this.isIntroSeen = false,
    this.amountMinor = StarterBudget.defaultAmountMinor,
    this.purchases = const [],
    this.friends = const [],
  });

  final OnboardingStatus status;
  final OnboardingStep step;

  /// Whoever has seen the intro goes straight to sign-up.
  final bool isIntroSeen;
  final int amountMinor;

  /// Newest last.
  final List<PracticePurchase> purchases;
  final List<DinnerFriend> friends;

  int get spentMinor =>
      purchases.fold(0, (sum, purchase) => sum + purchase.priceMinor);

  int get perDayMinor => StarterBudget.perDayMinor(amountMinor);

  /// Negative when the first day is overspent.
  int get leftTodayMinor => perDayMinor - spentMinor;

  int get tomorrowMinor => StarterBudget.nextDayMinor(amountMinor, spentMinor);

  /// The user and the friends who joined.
  int get people => friends.length + 1;

  int get shareMinor => practiceDinnerMinor ~/ people;

  OnboardingState copyWith({
    OnboardingStatus? status,
    OnboardingStep? step,
    bool? isIntroSeen,
    int? amountMinor,
    List<PracticePurchase>? purchases,
    List<DinnerFriend>? friends,
  }) => OnboardingState(
    status: status ?? this.status,
    step: step ?? this.step,
    isIntroSeen: isIntroSeen ?? this.isIntroSeen,
    amountMinor: amountMinor ?? this.amountMinor,
    purchases: purchases == null
        ? this.purchases
        : List.unmodifiable(purchases),
    friends: friends == null ? this.friends : List.unmodifiable(friends),
  );

  @override
  List<Object?> get props => [
    status,
    step,
    isIntroSeen,
    amountMinor,
    purchases,
    friends,
  ];
}
