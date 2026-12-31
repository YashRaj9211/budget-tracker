import 'package:flutter_app/core/error/result.dart';

/// What the intro keeps on the phone, before there is an account.
abstract interface class OnboardingRepository {
  Future<bool> isIntroSeen();

  Future<Result<void>> markIntroSeen();

  /// The amount waiting to become the new account's first budget.
  Future<int?> starterAmountMinor();

  Future<Result<void>> keepStarterAmount(int amountMinor);

  Future<Result<void>> clearStarterAmount();
}
