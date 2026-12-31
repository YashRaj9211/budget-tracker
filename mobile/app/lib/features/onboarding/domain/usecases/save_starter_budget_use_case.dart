import 'package:uuid/uuid.dart';

import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/entities/budget_entity.dart';
import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/budget/domain/usecases/save_budget_use_case.dart';
import 'package:flutter_app/features/data_sync/domain/repositories/data_sync_repository.dart';
import 'package:flutter_app/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:flutter_app/features/onboarding/domain/starter_budget.dart';

/// Saves the amount picked in the intro as a new account's first budget.
class SaveStarterBudgetUseCase {
  const SaveStarterBudgetUseCase(
    this._repository,
    this._saveBudgetUseCase,
    this._dataSyncRepository, [
    this._uuid = const Uuid(),
  ]);

  final OnboardingRepository _repository;
  final SaveBudgetUseCase _saveBudgetUseCase;
  final DataSyncRepository _dataSyncRepository;
  final Uuid _uuid;

  Future<Result<void>> call(String userId) async {
    final amountMinor = await _repository.starterAmountMinor();
    if (amountMinor == null) {
      return const Success(null);
    }
    // Data of an earlier account is removed when syncing starts. A budget
    // saved before that would be removed with it.
    await _dataSyncRepository.waitUntilReady(userId);
    final today = CalendarDate.today();
    final result = await _saveBudgetUseCase(
      id: _uuid.v4(),
      amountMinor: amountMinor,
      startDate: today,
      endDate: StarterBudget.endDate(today),
      alertThreshold: BudgetEntity.defaultAlertThreshold,
    );
    if (result case Failed()) {
      return result;
    }
    return _repository.clearStarterAmount();
  }
}
