import 'package:flutter_app/core/domain/entities/budget_entity.dart';
import 'package:flutter_app/features/budget/domain/repositories/budget_repository.dart';

class WatchBudgetsUseCase {
  const WatchBudgetsUseCase(this._repository);

  final BudgetRepository _repository;

  Stream<List<BudgetEntity>> call() => _repository.watchBudgets();
}
