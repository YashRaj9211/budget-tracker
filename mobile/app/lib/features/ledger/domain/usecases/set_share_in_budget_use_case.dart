import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/ledger/domain/repositories/ledger_repository.dart';

class SetShareInBudgetUseCase {
  const SetShareInBudgetUseCase(this._repository);

  final LedgerRepository _repository;

  Future<Result<void>> call({
    required String expenseId,
    required String userId,
    required bool includeInBudget,
  }) => _repository.setShareInBudget(
    expenseId: expenseId,
    userId: userId,
    includeInBudget: includeInBudget,
  );
}
