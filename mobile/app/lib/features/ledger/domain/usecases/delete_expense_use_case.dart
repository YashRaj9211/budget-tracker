import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/ledger/domain/repositories/ledger_repository.dart';

class DeleteExpenseUseCase {
  const DeleteExpenseUseCase(this._repository);

  final LedgerRepository _repository;

  Future<Result<void>> call(String id) => _repository.deleteExpense(id);
}
