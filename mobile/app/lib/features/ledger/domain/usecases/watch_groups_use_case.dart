import 'package:flutter_app/core/domain/entities/group_entity.dart';
import 'package:flutter_app/features/ledger/domain/repositories/ledger_repository.dart';

class WatchGroupsUseCase {
  const WatchGroupsUseCase(this._repository);

  final LedgerRepository _repository;

  Stream<List<GroupEntity>> call() => _repository.watchGroups();
}
