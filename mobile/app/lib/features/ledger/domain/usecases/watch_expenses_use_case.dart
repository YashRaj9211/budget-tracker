import 'package:flutter_app/core/domain/entities/expense_entity.dart';
import 'package:flutter_app/features/ledger/domain/repositories/ledger_repository.dart';

class WatchExpensesUseCase {
  const WatchExpensesUseCase(this._repository);

  final LedgerRepository _repository;

  Stream<List<ExpenseEntity>> call() => _repository.watchExpenses();
}
