/// Asset paths. Declared in `pubspec.yaml` by folder.
abstract final class AppAssets {
  /// App logo (`web/public/budget-tracker-icon.svg`).
  static const String logo = 'assets/images/logo.svg';

  /// Onboarding illustrations. Until a file is added, the screens fall back
  /// to the logo, so a missing image never breaks the flow.
  static const String onboardingWelcome =
      'assets/images/onboarding_welcome.png';
  static const String onboardingEmail = 'assets/images/onboarding_email.png';
  static const String onboardingLoading =
      'assets/images/onboarding_loading.png';
  static const String onboardingLoadingBlink =
      'assets/images/onboarding_loading_blink.png';

  /// Characters and props of the intro. The characters have blank eyes; see
  /// `BlobArt`.
  static const String onboardingYou = 'assets/images/onboarding_you.webp';
  static const String onboardingFriendGreen =
      'assets/images/onboarding_friend_green.webp';
  static const String onboardingFriendLavender =
      'assets/images/onboarding_friend_lavender.webp';
  static const String onboardingFriendCream =
      'assets/images/onboarding_friend_cream.webp';
  static const String onboardingHolder = 'assets/images/onboarding_holder.webp';
  static const String onboardingHands = 'assets/images/onboarding_hands.webp';
  static const String onboardingMail = 'assets/images/onboarding_mail.webp';
  static const String onboardingCoin = 'assets/images/onboarding_coin.webp';
  static const String onboardingPizza = 'assets/images/onboarding_pizza.webp';

  /// Empty-state illustrations.
  static const String emptyTransactions =
      'assets/images/empty_transactions.png';
  static const String emptyGroups = 'assets/images/empty_groups.png';
  static const String emptyGroupExpenses =
      'assets/images/empty_group_expenses.png';

  /// Analytics empty states.
  static const String analyticsNoHistory =
      'assets/images/analytics_no_history.png';
  static const String analyticsNoSpending =
      'assets/images/analytics_no_spending.png';
  static const String analyticsNoBudget =
      'assets/images/analytics_no_budget.png';

  /// Home budget card: pot full, running low, tipped over.
  static const String budgetHappy = 'assets/images/budget_happy.png';
  static const String budgetWatchful = 'assets/images/budget_watchful.png';
  static const String budgetOver = 'assets/images/budget_over.png';

  /// Group covers, picked from the group name.
  static const String groupTrip = 'assets/images/group_trip.png';
  static const String groupHome = 'assets/images/group_home.png';
  static const String groupFood = 'assets/images/group_food.png';
  static const String groupParty = 'assets/images/group_party.png';
  static const String groupFriends = 'assets/images/group_friends.png';

  /// Analytics summary and insight cards.
  static const String analyticsSpent = 'assets/images/analytics_spent.png';
  static const String analyticsSaved = 'assets/images/analytics_saved.png';
  static const String analyticsInsights =
      'assets/images/analytics_insights.png';

  /// Profile header band.
  static const String profileBanner = 'assets/images/profile_banner.png';

  /// Avatar for accounts without a name.
  static const String profileAvatarEmpty =
      'assets/images/profile_avatar_empty.png';

  /// Log-out sheet.
  static const String profileLogOut = 'assets/images/profile_logout.png';
}
