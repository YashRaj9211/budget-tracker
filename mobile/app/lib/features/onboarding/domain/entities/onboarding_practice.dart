import 'package:flutter_app/core/domain/category_suggestion.dart';

/// The steps of the intro, in order.
enum OnboardingStep {
  welcome,
  budget,
  spend,
  split,
  ready;

  /// Steps that show "1 of 3" and Skip.
  bool get isNumbered => index > welcome.index && index < ready.index;

  static final int numberedCount = values.where((s) => s.isNumbered).length;
}

/// Things to "buy" in the practice step. Nothing here is saved.
enum PracticePurchase {
  chai(priceMinor: 2000, category: 'Food'),
  auto(priceMinor: 12000, category: 'Travel'),
  lunch(priceMinor: 24000, category: 'Food'),
  movie(priceMinor: 38000, category: 'Entertainment'),
  shoes(priceMinor: 249900, category: CategorySuggestion.other);

  const PracticePurchase({required this.priceMinor, required this.category});

  final int priceMinor;
  final String category;
}

/// Friends who can join the practice dinner.
enum DinnerFriend { meera, kabir, zoya }

/// The practice dinner bill.
const int practiceDinnerMinor = 120000;
