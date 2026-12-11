import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/ledger/domain/repositories/ledger_repository.dart';

class DiscardExpenseChangeUseCase {
  const DiscardExpenseChangeUseCase(this._repository);

  final LedgerRepository _repository;

  Future<Result<void>> call(String id) => _repository.discardExpenseChange(id);
}
