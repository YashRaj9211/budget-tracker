import 'package:flutter_app/core/utils/stream_combine.dart';
import 'package:flutter_app/features/budget/domain/repositories/budget_repository.dart';
import 'package:flutter_app/features/home/domain/entities/home_data.dart';
import 'package:flutter_app/features/ledger/domain/repositories/ledger_repository.dart';

class WatchHomeDataUseCase {
  const WatchHomeDataUseCase(this._ledgerRepository, this._budgetRepository);

  final LedgerRepository _ledgerRepository;
  final BudgetRepository _budgetRepository;

  Stream<HomeData> call() =>
      combineLatest3(
        _ledgerRepository.watchExpenses(),
        _budgetRepository.watchBudgets(),
        _ledgerRepository.watchCategories(),
      ).map(
        (values) => HomeData(
          expenses: values.$1,
          budgets: values.$2,
          categories: values.$3,
        ),
      );
}
