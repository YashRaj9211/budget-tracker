import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import 'package:flutter_app/core/domain/amount_expression.dart';
import 'package:flutter_app/core/domain/category_suggestion.dart';
import 'package:flutter_app/core/domain/entities/category_entity.dart';
import 'package:flutter_app/core/domain/entities/expense_entity.dart';
import 'package:flutter_app/core/domain/money.dart';
import 'package:flutter_app/core/error/failures.dart';
import 'package:flutter_app/features/ledger/domain/entities/expense_draft.dart';
import 'package:flutter_app/features/ledger/domain/usecases/save_expense_use_case.dart';
import 'package:flutter_app/features/ledger/domain/usecases/watch_categories_use_case.dart';
import 'package:flutter_app/features/transactions/presentation/bloc/transaction_form_event.dart';
import 'package:flutter_app/features/transactions/presentation/bloc/transaction_form_state.dart';

/// Add / edit sheet for expenses and income. Splits are handled by the
/// split form.
class TransactionFormBloc
    extends Bloc<TransactionFormEvent, TransactionFormState> {
  TransactionFormBloc({
    required this._watchCategoriesUseCase,
    required this._saveExpenseUseCase,
  }) : super(const TransactionFormState()) {
    on<OpenTransactionForm>(_onOpen, transformer: restartable());
    on<ChangeFormType>(_onChangeType);
    on<ChangeFormAmount>(_onChangeAmount);
    on<AppendFormOperator>(_onAppendOperator);
    on<ChangeFormDescription>(_onChangeDescription);
    on<ChangeFormDate>(_onChangeDate);
    on<SelectFormCategory>(_onSelectCategory);
    on<ToggleFormBudget>(_onToggleBudget);
    on<SubmitTransactionForm>(_onSubmit, transformer: droppable());
  }

  final WatchCategoriesUseCase _watchCategoriesUseCase;
  final SaveExpenseUseCase _saveExpenseUseCase;

  static const String _defaultCategory = 'Food';

  CategoryEntity? _byName(List<CategoryEntity> categories, String? name) {
    if (name == null) {
      return null;
    }
    for (final category in categories) {
      if (category.name.toLowerCase() == name.toLowerCase()) {
        return category;
      }
    }
    return null;
  }

  Future<void> _onOpen(
    OpenTransactionForm event,
    Emitter<TransactionFormState> emit,
  ) async {
    final editing = event.editing;
    emit(
      TransactionFormState(
        status: TransactionFormStatus.editing,
        me: event.me,
        date: editing?.expenseDate ?? event.today,
        type: editing?.type ?? ExpenseType.personal,
        amountText: editing == null
            ? ''
            : (editing.amountMinor / Money.paisePerRupee)
                  .toStringAsFixed(2)
                  .replaceAll(RegExp(r'\.?0+$'), ''),
        description: editing?.description ?? '',
        categoryId: editing?.categoryId,
        includeInBudget: editing?.includeInBudget ?? true,
        editingId: editing?.id,
        hasPickedCategory: editing != null,
      ),
    );
    await emit.forEach<List<CategoryEntity>>(
      _watchCategoriesUseCase(),
      onData: (categories) {
        final needsDefault =
            !state.hasPickedCategory &&
            state.categoryId == null &&
            !state.isIncome;
        return state.copyWith(
          categories: categories,
          categoryId: needsDefault
              ? _byName(categories, _defaultCategory)?.id
              : null,
        );
      },
    );
  }

  void _onChangeType(ChangeFormType event, Emitter<TransactionFormState> emit) {
    final isIncome = event.type == ExpenseType.income;
    emit(
      state.copyWith(
        type: event.type,
        clearFailure: true,
        clearCategory: isIncome && !state.hasPickedCategory,
        categoryId: !isIncome && state.categoryId == null
            ? _byName(state.categories, _defaultCategory)?.id
            : null,
      ),
    );
  }

  void _onChangeAmount(
    ChangeFormAmount event,
    Emitter<TransactionFormState> emit,
  ) => emit(state.copyWith(amountText: event.text, clearFailure: true));

  void _onAppendOperator(
    AppendFormOperator event,
    Emitter<TransactionFormState> emit,
  ) => emit(
    state.copyWith(
      amountText: AmountExpression.appendOperator(
        state.amountText,
        event.operator,
      ),
    ),
  );

  void _onChangeDescription(
    ChangeFormDescription event,
    Emitter<TransactionFormState> emit,
  ) {
    final suggested = state.hasPickedCategory || state.isIncome
        ? null
        : _byName(state.categories, CategorySuggestion.suggest(event.text));
    emit(state.copyWith(description: event.text, categoryId: suggested?.id));
  }

  void _onChangeDate(
    ChangeFormDate event,
    Emitter<TransactionFormState> emit,
  ) => emit(state.copyWith(date: event.date));

  void _onSelectCategory(
    SelectFormCategory event,
    Emitter<TransactionFormState> emit,
  ) => emit(
    state.copyWith(
      categoryId: event.categoryId,
      clearCategory: event.categoryId == null,
      hasPickedCategory: true,
    ),
  );

  void _onToggleBudget(
    ToggleFormBudget event,
    Emitter<TransactionFormState> emit,
  ) => emit(state.copyWith(includeInBudget: !state.includeInBudget));

  Future<void> _onSubmit(
    SubmitTransactionForm event,
    Emitter<TransactionFormState> emit,
  ) async {
    final me = state.me;
    final date = state.date;
    final amount = AmountExpression.evaluate(state.amountText);
    if (me == null || date == null) {
      return;
    }
    if (amount == null || amount <= 0) {
      emit(
        state.copyWith(
          status: TransactionFormStatus.failure,
          failure: const ValidationFailure(
            reason: ValidationReason.amountInvalid,
          ),
        ),
      );
      return;
    }
    emit(
      state.copyWith(status: TransactionFormStatus.saving, clearFailure: true),
    );
    final categoryName = _categoryName(state);
    final result = await _saveExpenseUseCase(
      ExpenseDraft(
        type: state.type,
        amountMinor: amount,
        description: state.description,
        expenseDate: date,
        payer: me,
        categoryId: state.categoryId,
        includeInBudget: state.isIncome ? true : state.includeInBudget,
      ),
      id: state.editingId,
      categoryName: categoryName,
    );
    emit(
      result.fold(
        (failure) => state.copyWith(
          status: TransactionFormStatus.failure,
          failure: failure,
        ),
        (_) => state.copyWith(status: TransactionFormStatus.saved),
      ),
    );
  }

  String? _categoryName(TransactionFormState current) {
    for (final category in current.categories) {
      if (category.id == current.categoryId) {
        return category.name;
      }
    }
    return null;
  }
}
