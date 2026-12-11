import 'package:flutter_app/core/data/entry_preferences_store.dart';
import 'package:flutter_app/core/utils/stream_combine.dart';
import 'package:flutter_app/features/budget/domain/repositories/budget_repository.dart';
import 'package:flutter_app/features/home/domain/entities/home_data.dart';
import 'package:flutter_app/features/ledger/domain/repositories/ledger_repository.dart';

class WatchHomeDataUseCase {
  const WatchHomeDataUseCase(
    this._ledgerRepository,
    this._budgetRepository,
    this._entryPreferences,
  );

  final LedgerRepository _ledgerRepository;
  final BudgetRepository _budgetRepository;
  final EntryPreferencesStore _entryPreferences;

  Stream<HomeData> call() =>
      combineLatest2(
        combineLatest3(
          _ledgerRepository.watchExpenses(),
          _budgetRepository.watchBudgets(),
          _ledgerRepository.watchCategories(),
        ),
        _entryPreferences.watchMeta(),
      ).map(
        (values) => HomeData(
          expenses: values.$1.$1,
          budgets: values.$1.$2,
          categories: values.$1.$3,
          meta: values.$2,
        ),
      );
}
