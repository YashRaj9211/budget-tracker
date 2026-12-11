import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/ledger/domain/repositories/ledger_repository.dart';

class SetSimplifyDebtsUseCase {
  const SetSimplifyDebtsUseCase(this._repository);

  final LedgerRepository _repository;

  Future<Result<void>> call({
    required String groupId,
    required bool simplify,
  }) => _repository.setSimplifyDebts(groupId: groupId, simplify: simplify);
}
