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

  /// Avatar for accounts without a name.
  static const String profileAvatarEmpty =
      'assets/images/profile_avatar_empty.png';

  /// Log-out sheet.
  static const String profileLogOut = 'assets/images/profile_logout.png';
}
