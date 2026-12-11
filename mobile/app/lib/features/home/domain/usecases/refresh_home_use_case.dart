import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/budget/domain/repositories/budget_repository.dart';
import 'package:flutter_app/features/ledger/domain/repositories/ledger_repository.dart';

/// Reloads expenses, categories and budgets; reports the first failure.
class RefreshHomeUseCase {
  const RefreshHomeUseCase(this._ledgerRepository, this._budgetRepository);

  final LedgerRepository _ledgerRepository;
  final BudgetRepository _budgetRepository;

  Future<Result<void>> call() async {
    final (ledger, budgets) = await (
      _ledgerRepository.refresh(),
      _budgetRepository.refresh(),
    ).wait;
    return ledger is Failed<void> ? ledger : budgets;
  }
}
