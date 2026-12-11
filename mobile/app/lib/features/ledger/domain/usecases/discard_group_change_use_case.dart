import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/ledger/domain/repositories/ledger_repository.dart';

class DiscardGroupChangeUseCase {
  const DiscardGroupChangeUseCase(this._repository);

  final LedgerRepository _repository;

  Future<Result<void>> call(String groupId) =>
      _repository.discardGroupChange(groupId);
}
