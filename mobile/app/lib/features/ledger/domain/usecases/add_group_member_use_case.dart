import 'package:flutter_app/core/domain/entities/person_ref.dart';
import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/ledger/domain/repositories/ledger_repository.dart';

class AddGroupMemberUseCase {
  const AddGroupMemberUseCase(this._repository);

  final LedgerRepository _repository;

  Future<Result<void>> call({
    required String groupId,
    required PersonRef person,
  }) => _repository.addGroupMember(groupId: groupId, person: person);
}
