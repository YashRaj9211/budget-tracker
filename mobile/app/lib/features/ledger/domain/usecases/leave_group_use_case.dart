import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/ledger/domain/repositories/ledger_repository.dart';

class LeaveGroupUseCase {
  const LeaveGroupUseCase(this._repository);

  final LedgerRepository _repository;

  Future<Result<void>> call(String groupId) => _repository.leaveGroup(groupId);
}
