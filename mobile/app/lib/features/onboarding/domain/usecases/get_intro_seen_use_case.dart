import 'package:flutter_app/features/onboarding/domain/repositories/onboarding_repository.dart';

class GetIntroSeenUseCase {
  const GetIntroSeenUseCase(this._repository);

  final OnboardingRepository _repository;

  Future<bool> call() => _repository.isIntroSeen();
}
