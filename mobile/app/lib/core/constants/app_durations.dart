/// Timing values used by the UI and BLoCs.
abstract final class AppDurations {
  /// Delay after typing stops before checking a username (`Auth.tsx`).
  static const Duration usernameCheckDebounce = Duration(milliseconds: 350);

  /// Wait before a verification code can be sent again.
  static const int resendCodeSeconds = 30;
  static const Duration tick = Duration(seconds: 1);

  static const Duration fast = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 400);

  /// Intro: a blob moving to its next scene, one blink, and how long the
  /// eyes stay on the last touch.
  static const Duration travel = Duration(milliseconds: 620);
  static const Duration blink = Duration(milliseconds: 240);
  static const Duration gazeRest = Duration(milliseconds: 900);

  static const Duration snackbar = Duration(seconds: 3);

  /// Skeleton pulse (`animate-pulse`, 2 s).
  static const Duration pulse = Duration(seconds: 2);

  /// `AnimatedLogo.css`: idle float (4 s) and loading bob (1.6 s).
  static const Duration logoIdle = Duration(seconds: 4);
  static const Duration logoLoading = Duration(milliseconds: 1600);
  static const Duration logoSuccess = Duration(milliseconds: 900);
  static const Duration logoError = Duration(milliseconds: 1800);

  /// `statusSheet.execute`: the processing state shows at least this long.
  static const Duration statusMinProcessing = Duration(milliseconds: 900);

  /// "Saved!" on the budget save button (`BudgetForm.tsx`).
  static const Duration budgetSavedFlash = Duration(seconds: 2);
}
