import 'package:flutter_app/features/onboarding/domain/repositories/onboarding_repository.dart';

class GetStarterAmountUseCase {
  const GetStarterAmountUseCase(this._repository);

  final OnboardingRepository _repository;

  Future<int?> call() => _repository.starterAmountMinor();
}
