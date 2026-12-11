import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/ledger/domain/repositories/ledger_repository.dart';

class RefreshLedgerUseCase {
  const RefreshLedgerUseCase(this._repository);

  final LedgerRepository _repository;

  Future<Result<void>> call() => _repository.refresh();
}
