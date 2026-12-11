import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/budget/domain/repositories/budget_repository.dart';

class RefreshBudgetsUseCase {
  const RefreshBudgetsUseCase(this._repository);

  final BudgetRepository _repository;

  Future<Result<void>> call() => _repository.refresh();
}
