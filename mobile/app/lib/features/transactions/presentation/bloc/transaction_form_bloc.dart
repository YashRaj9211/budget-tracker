import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import 'package:flutter_app/core/data/entry_preferences_store.dart';
import 'package:flutter_app/core/domain/amount_expression.dart';
import 'package:flutter_app/core/domain/category_suggestion.dart';
import 'package:flutter_app/core/domain/entities/category_entity.dart';
import 'package:flutter_app/core/domain/entities/expense_entity.dart';
import 'package:flutter_app/core/domain/money.dart';
import 'package:flutter_app/core/error/failures.dart';
import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/core/utils/stream_combine.dart';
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
    required this._entryPreferences,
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
    on<SelectFormMethod>(
      (event, emit) => emit(state.copyWith(account: event.name)),
    );
    on<AddFormMethod>(_onAddMethod);
    on<DeleteFormMethod>(_onDeleteMethod);
    on<AddFormCategory>(_onAddCategory);
    on<DeleteFormCategory>(_onDeleteCategory);
    on<SubmitTransactionForm>(_onSubmit, transformer: droppable());
  }

  final EntryPreferencesStore _entryPreferences;
  final WatchCategoriesUseCase _watchCategoriesUseCase;
  final SaveExpenseUseCase _saveExpenseUseCase;

  static const String _defaultCategory = 'Food';
  static const String _customPrefix = 'custom:';

  static bool isCustomId(String? id) => id?.startsWith(_customPrefix) ?? false;

  /// Server category names and the ones added on this phone, minus the
  /// ones removed from the form.
  static List<CategoryEntity> _merge(
    List<CategoryEntity> server,
    List<String> custom,
    List<String> hidden,
  ) {
    final hiddenLower = {for (final name in hidden) name.toLowerCase()};
    final serverNames = {for (final c in server) c.name.toLowerCase()};
    return [
      for (final category in server)
        if (!hiddenLower.contains(category.name.toLowerCase())) category,
      for (final name in custom)
        if (!serverNames.contains(name.toLowerCase()))
          CategoryEntity(id: '$_customPrefix$name', name: name, colorHex: ''),
    ];
  }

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
    final meta = editing == null
        ? null
        : (await _entryPreferences.watchMeta().first)[editing.id];
    final lastMethod = await _entryPreferences.lastMethod();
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
        categoryId: editing?.categoryId ?? _customId(meta?.category),
        includeInBudget: editing?.includeInBudget ?? true,
        editingId: editing?.id,
        hasPickedCategory: editing != null,
        account: meta?.account ?? lastMethod,
      ),
    );
    await emit.forEach<
      (List<CategoryEntity>, List<String>, List<String>, List<String>)
    >(
      _watch(),
      onData: (values) {
        final (server, custom, hidden, methods) = values;
        final categories = _merge(server, custom, hidden);
        final needsDefault =
            !state.hasPickedCategory &&
            state.categoryId == null &&
            !state.isIncome;
        final account = methods.contains(state.account)
            ? state.account
            : (methods.contains('Cash') ? 'Cash' : methods.firstOrNull);
        return state.copyWith(
          categories: categories,
          methods: methods,
          account: account,
          categoryId: needsDefault
              ? (_byName(categories, _defaultCategory) ??
                        categories.firstOrNull)
                    ?.id
              : null,
        );
      },
    );
  }

  static String? _customId(String? name) =>
      name == null ? null : '$_customPrefix$name';

  Stream<(List<CategoryEntity>, List<String>, List<String>, List<String>)>
  _watch() => combineLatest3(
    _watchCategoriesUseCase(),
    combineLatest2(
      _entryPreferences.watchCustomCategories(),
      _entryPreferences.watchHiddenCategories(),
    ),
    _entryPreferences.watchMethods(),
  ).map((v) => (v.$1, v.$2.$1, v.$2.$2, v.$3));

  Future<void> _onAddMethod(
    AddFormMethod event,
    Emitter<TransactionFormState> emit,
  ) async {
    await _entryPreferences.addMethod(event.name);
    emit(state.copyWith(account: event.name.trim()));
  }

  Future<void> _onDeleteMethod(
    DeleteFormMethod event,
    Emitter<TransactionFormState> emit,
  ) => _entryPreferences.deleteMethod(event.name);

  Future<void> _onAddCategory(
    AddFormCategory event,
    Emitter<TransactionFormState> emit,
  ) async {
    final name = event.name.trim();
    if (name.isEmpty) {
      return;
    }
    await _entryPreferences.addCategory(name);
    // Wait for the stream to carry the new list, then pick it.
    final existing = _byName(state.categories, name);
    emit(
      state.copyWith(
        categoryId: existing?.id ?? '$_customPrefix$name',
        hasPickedCategory: true,
      ),
    );
  }

  Future<void> _onDeleteCategory(
    DeleteFormCategory event,
    Emitter<TransactionFormState> emit,
  ) async {
    CategoryEntity? target;
    for (final category in state.categories) {
      if (category.id == event.categoryId) {
        target = category;
      }
    }
    if (target == null) {
      return;
    }
    await _entryPreferences.deleteCategory(
      target.name,
      isCustom: isCustomId(target.id),
    );
    if (state.categoryId == target.id) {
      final remaining = state.categories.where((c) => c.id != target!.id);
      emit(state.copyWith(categoryId: remaining.firstOrNull?.id));
    }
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
        categoryId: isCustomId(state.categoryId) ? null : state.categoryId,
        includeInBudget: state.isIncome ? true : state.includeInBudget,
      ),
      id: state.editingId,
      categoryName: categoryName,
    );
    if (result case Success<String>(:final value)) {
      await _entryPreferences.saveEntry(
        value,
        account: state.account,
        category: isCustomId(state.categoryId) ? categoryName : null,
      );
    }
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
