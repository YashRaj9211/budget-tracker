import 'package:flutter_app/core/domain/entities/person_ref.dart';
import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/ledger/domain/repositories/ledger_repository.dart';

/// [me] is always a member (and admin); [members] are accepted friends.
class CreateGroupUseCase {
  const CreateGroupUseCase(this._repository);

  final LedgerRepository _repository;

  Future<Result<String>> call({
    required String name,
    required PersonRef me,
    required List<PersonRef> members,
    String? description,
  }) => _repository.createGroup(
    name: name,
    description: description,
    me: me,
    members: members,
  );
}
