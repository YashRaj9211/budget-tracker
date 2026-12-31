import 'package:flutter_app/core/error/exceptions.dart';
import 'package:flutter_app/core/error/failure_mapper.dart';
import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/core/utils/app_logger.dart';
import 'package:flutter_app/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:flutter_app/features/onboarding/domain/repositories/onboarding_repository.dart';

class OnboardingRepositoryImpl implements OnboardingRepository {
  const OnboardingRepositoryImpl(this._local);

  final OnboardingLocalDataSource _local;

  /// Unreadable storage counts as seen, or the intro would come back on
  /// every start.
  @override
  Future<bool> isIntroSeen() async {
    try {
      return await _local.isIntroSeen();
    } on AppException catch (error, stackTrace) {
      AppLogger.error('Reading the intro state failed', error, stackTrace);
      return true;
    }
  }

  @override
  Future<int?> starterAmountMinor() async {
    try {
      return await _local.readStarterAmount();
    } on AppException catch (error, stackTrace) {
      AppLogger.error('Reading the starter amount failed', error, stackTrace);
      return null;
    }
  }

  @override
  Future<Result<void>> markIntroSeen() => _guard(_local.markIntroSeen);

  @override
  Future<Result<void>> keepStarterAmount(int amountMinor) =>
      _guard(() => _local.writeStarterAmount(amountMinor));

  @override
  Future<Result<void>> clearStarterAmount() =>
      _guard(_local.deleteStarterAmount);

  Future<Result<void>> _guard(Future<void> Function() action) async {
    try {
      await action();
      return const Success(null);
    } on AppException catch (error) {
      return Failed(mapExceptionToFailure(error));
    }
  }
}
