import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/ledger/domain/repositories/ledger_repository.dart';

class SettleShareUseCase {
  const SettleShareUseCase(this._repository);

  final LedgerRepository _repository;

  Future<Result<void>> call({
    required String expenseId,
    required String userId,
  }) => _repository.settleShare(expenseId: expenseId, userId: userId);
}
