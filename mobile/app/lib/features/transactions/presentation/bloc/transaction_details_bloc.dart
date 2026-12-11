import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import 'package:flutter_app/core/utils/stream_combine.dart';
import 'package:flutter_app/features/ledger/domain/usecases/delete_expense_use_case.dart';
import 'package:flutter_app/features/ledger/domain/usecases/settle_share_use_case.dart';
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
  }) : super(const TransactionDetailsState()) {
    on<WatchTransaction>(_onWatch, transformer: restartable());
    on<DeleteTransaction>(_onDelete, transformer: droppable());
    on<SettleShare>(_onSettle, transformer: droppable());
  }

  final WatchExpensesUseCase _watchExpensesUseCase;
  final WatchCategoriesUseCase _watchCategoriesUseCase;
  final DeleteExpenseUseCase _deleteExpenseUseCase;
  final SettleShareUseCase _settleShareUseCase;

  Future<void> _onWatch(
    WatchTransaction event,
    Emitter<TransactionDetailsState> emit,
  ) async {
    await emit.forEach(
      combineLatest2(_watchExpensesUseCase(), _watchCategoriesUseCase()),
      onData: (values) {
        if (state.status == TransactionDetailsStatus.deleting ||
            state.status == TransactionDetailsStatus.deleted) {
          return state;
        }
        final (expenses, categories) = values;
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
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: TransactionDetailsStatus.failure,
          failure: failure,
        ),
      ),
      (_) {},
    );
  }
}
