import 'package:flutter_app/core/domain/entities/expense_entity.dart';
import 'package:flutter_app/core/domain/entities/group_entity.dart';
import 'package:flutter_app/core/utils/stream_combine.dart';
import 'package:flutter_app/features/ledger/domain/repositories/ledger_repository.dart';

/// Groups and expenses, re-emitted when either changes.
class WatchSplitDataUseCase {
  const WatchSplitDataUseCase(this._repository);

  final LedgerRepository _repository;

  Stream<(List<GroupEntity>, List<ExpenseEntity>)> call() =>
      combineLatest2(_repository.watchGroups(), _repository.watchExpenses());
}
