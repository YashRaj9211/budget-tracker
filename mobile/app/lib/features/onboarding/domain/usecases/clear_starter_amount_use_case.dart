import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/onboarding/domain/repositories/onboarding_repository.dart';

/// Signing in to an existing account: it keeps its own budgets.
class ClearStarterAmountUseCase {
  const ClearStarterAmountUseCase(this._repository);

  final OnboardingRepository _repository;

  Future<Result<void>> call() => _repository.clearStarterAmount();
}
