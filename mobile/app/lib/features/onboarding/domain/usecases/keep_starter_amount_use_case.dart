import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/onboarding/domain/repositories/onboarding_repository.dart';

class KeepStarterAmountUseCase {
  const KeepStarterAmountUseCase(this._repository);

  final OnboardingRepository _repository;

  Future<Result<void>> call(int amountMinor) =>
      _repository.keepStarterAmount(amountMinor);
}
