import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/budget/domain/repositories/budget_repository.dart';

class DiscardBudgetChangeUseCase {
  const DiscardBudgetChangeUseCase(this._repository);

  final BudgetRepository _repository;

  Future<Result<void>> call(String id) => _repository.discardChange(id);
}
