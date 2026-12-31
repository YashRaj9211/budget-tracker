import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import 'package:flutter_app/core/data/entry_preferences_store.dart';
import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/core/utils/stream_combine.dart';
import 'package:flutter_app/features/ledger/domain/usecases/delete_expense_use_case.dart';
import 'package:flutter_app/features/ledger/domain/usecases/settle_share_use_case.dart';
import 'package:flutter_app/features/ledger/domain/usecases/set_share_in_budget_use_case.dart';
import 'package:flutter_app/features/ledger/domain/usecases/watch_categories_use_case.dart';
import 'package:flutter_app/features/ledger/domain/usecases/watch_expenses_use_case.dart';
import 'package:flutter_app/features/transactions/presentation/bloc/transaction_details_event.dart';
import 'package:flutter_app/features/transactions/presentation/bloc/transaction_details_state.dart';

class TransactionDetailsBloc
    extends Bloc<TransactionDetailsEvent, TransactionDetailsState> {
  TransactionDetailsBloc({
    required this._watchExpensesUseCase,
    required this._watchCategoriesUseCase,
    required this._deleteExpenseUseCase,
    required this._settleShareUseCase,
    required this._setShareInBudgetUseCase,
    required this._entryPreferences,
  }) : super(const TransactionDetailsState()) {
    on<WatchTransaction>(_onWatch, transformer: restartable());
    on<DeleteTransaction>(_onDelete, transformer: droppable());
    on<ChangeShareInBudget>(_onChangeBudget, transformer: sequential());
    on<SettleShare>(_onSettle, transformer: droppable());
  }

  final WatchExpensesUseCase _watchExpensesUseCase;
  final WatchCategoriesUseCase _watchCategoriesUseCase;
  final DeleteExpenseUseCase _deleteExpenseUseCase;
  final SettleShareUseCase _settleShareUseCase;
  final SetShareInBudgetUseCase _setShareInBudgetUseCase;
  final EntryPreferencesStore _entryPreferences;

  Future<void> _onWatch(
    WatchTransaction event,
    Emitter<TransactionDetailsState> emit,
  ) async {
    await emit.forEach(
      combineLatest3(
        _watchExpensesUseCase(),
        _watchCategoriesUseCase(),
        _entryPreferences.watchMeta(),
      ),
      onData: (values) {
        if (state.status == TransactionDetailsStatus.deleting ||
            state.status == TransactionDetailsStatus.deleted) {
          return state;
        }
        final (expenses, categories, meta) = values;
        for (final expense in expenses) {
          if (expense.id != event.id) {
            continue;
          }
          String? name;
          for (final category in categories) {
            if (category.id == expense.categoryId) {
              name = category.name;
            }
          }
          return TransactionDetailsState(
            status: TransactionDetailsStatus.loaded,
            expense: expense,
            categoryName: name,
            account: meta[expense.id]?.account,
            settledCount: state.settledCount,
            settleFailureCount: state.settleFailureCount,
          );
        }
        return const TransactionDetailsState(
          status: TransactionDetailsStatus.notFound,
        );
      },
    );
  }

  Future<void> _onDelete(
    DeleteTransaction event,
    Emitter<TransactionDetailsState> emit,
  ) async {
    final expense = state.expense;
    if (expense == null) {
      return;
    }
    emit(state.copyWith(status: TransactionDetailsStatus.deleting));
    final result = await _deleteExpenseUseCase(expense.id);
    emit(
      result.fold(
        (failure) => state.copyWith(
          status: TransactionDetailsStatus.failure,
          failure: failure,
        ),
        (_) => state.copyWith(status: TransactionDetailsStatus.deleted),
      ),
    );
  }

  /// The new value comes back through the watched expense.
  Future<void> _onChangeBudget(
    ChangeShareInBudget event,
    Emitter<TransactionDetailsState> emit,
  ) async {
    final expense = state.expense;
    if (expense == null) {
      return;
    }
    final result = await _setShareInBudgetUseCase(
      expenseId: expense.id,
      userId: event.userId,
      includeInBudget: event.includeInBudget,
    );
    if (result case Failed<void>(:final failure)) {
      emit(
        state.copyWith(
          status: TransactionDetailsStatus.failure,
          failure: failure,
        ),
      );
    }
  }

  Future<void> _onSettle(
    SettleShare event,
    Emitter<TransactionDetailsState> emit,
  ) async {
    final expense = state.expense;
    if (expense == null) {
      return;
    }
    final result = await _settleShareUseCase(
      expenseId: expense.id,
      userId: event.userId,
    );
    emit(
      result.fold(
        (failure) => state.copyWith(
          failure: failure,
          settleFailureCount: state.settleFailureCount + 1,
        ),
        (_) => state.copyWith(settledCount: state.settledCount + 1),
      ),
    );
  }
}
