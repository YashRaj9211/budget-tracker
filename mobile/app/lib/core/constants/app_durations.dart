/// Timing values used by the UI and BLoCs.
abstract final class AppDurations {
  /// Delay after typing stops before checking a username (`Auth.tsx`).
  static const Duration usernameCheckDebounce = Duration(milliseconds: 350);

  /// Wait before a verification code can be sent again.
  static const int resendCodeSeconds = 30;
  static const Duration tick = Duration(seconds: 1);

  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 300);

  static const Duration snackbar = Duration(seconds: 3);

  /// Skeleton pulse (`animate-pulse`, 2 s).
  static const Duration pulse = Duration(seconds: 2);
}
