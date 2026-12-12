import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:uuid/uuid.dart';

import 'package:flutter_app/core/data/entry_preferences_store.dart';
import 'package:flutter_app/core/domain/budget_math.dart';
import 'package:flutter_app/core/domain/category_list.dart';
import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/entities/budget_entity.dart';
import 'package:flutter_app/core/domain/feed.dart';
import 'package:flutter_app/core/utils/stream_combine.dart';
import 'package:flutter_app/features/budget/domain/usecases/delete_budget_use_case.dart';
import 'package:flutter_app/features/budget/domain/usecases/save_budget_use_case.dart';
import 'package:flutter_app/features/budget/domain/usecases/watch_budgets_use_case.dart';
import 'package:flutter_app/features/budget/presentation/bloc/budget_settings_event.dart';
import 'package:flutter_app/features/budget/presentation/bloc/budget_settings_state.dart';
import 'package:flutter_app/features/ledger/domain/usecases/watch_categories_use_case.dart';
import 'package:flutter_app/features/ledger/domain/usecases/watch_expenses_use_case.dart';

class BudgetSettingsBloc
    extends Bloc<BudgetSettingsEvent, BudgetSettingsState> {
  BudgetSettingsBloc({
    required this._watchBudgetsUseCase,
    required this._watchExpensesUseCase,
    required this._saveBudgetUseCase,
    required this._deleteBudgetUseCase,
    required this._watchCategoriesUseCase,
    required this._entryPreferences,
  }) : super(_initial(CalendarDate.today())) {
    on<WatchBudgetSettings>(_onWatch, transformer: restartable());
    on<ApplyBudgetPreset>(_onPreset);
    on<ChangeBudgetStart>(_onStart);
    on<ChangeBudgetEnd>(_onEnd);
    on<ChangeBudgetLimit>(_onLimit);
    on<ChangeBudgetThreshold>(
      (event, emit) => emit(state.copyWith(alertThreshold: event.percent)),
    );
    on<RevealBudgetErrors>(
      (event, emit) => emit(state.copyWith(showErrors: true)),
    );
    on<DeleteBudgetCategory>(_onDeleteCategory);
    on<DeleteBudgetMethod>(_onDeleteMethod);
    on<SaveBudget>(_onSave, transformer: droppable());
    on<RemoveBudget>(_onRemove, transformer: droppable());
  }

  final WatchBudgetsUseCase _watchBudgetsUseCase;
  final WatchExpensesUseCase _watchExpensesUseCase;
  final SaveBudgetUseCase _saveBudgetUseCase;
  final DeleteBudgetUseCase _deleteBudgetUseCase;
  final WatchCategoriesUseCase _watchCategoriesUseCase;
  final EntryPreferencesStore _entryPreferences;

  static const Uuid _uuid = Uuid();
  static const int _defaultSpanDays = 29;
  static const int _next14 = 13;
  static const int _next7 = 6;

  List<BudgetEntity> _budgets = const [];
  String _userId = '';

  static BudgetSettingsState _initial(CalendarDate today) =>
      BudgetSettingsState(
        formId: _uuid.v4(),
        start: today,
        end: today.addDays(_defaultSpanDays),
      );

  Future<void> _onWatch(
    WatchBudgetSettings event,
    Emitter<BudgetSettingsState> emit,
  ) async {
    _userId = event.userId;
    emit(_initial(event.today));
    await Future.wait([
      emit.forEach(
        combineLatest3(
          _watchCategoriesUseCase(),
          combineLatest2(
            _entryPreferences.watchCustomCategories(),
            _entryPreferences.watchHiddenCategories(),
          ),
          _entryPreferences.watchMethods(),
        ),
        onData: (values) {
          final (server, (custom, hidden), methods) = values;
          return state.copyWith(
            categories: CategoryList.merge(server, custom, hidden),
            methods: methods,
          );
        },
      ),
      _watchBudgets(emit),
    ]);
  }

  Future<void> _watchBudgets(Emitter<BudgetSettingsState> emit) => emit.forEach(
    combineLatest2(_watchBudgetsUseCase(), _watchExpensesUseCase()),
    onData: (values) {
      final (budgets, expenses) = values;
      _budgets = budgets;
      final feed = Feed.build(expenses, _userId);
      final today = CalendarDate.today();
      final items = [
        for (final budget in BudgetMath.sorted(budgets))
          BudgetListItem(
            budget: budget,
            phase: BudgetMath.phase(budget, today),
            spentMinor: BudgetMath.spentIn(budget, feed),
          ),
      ];
      items.sort((a, b) {
        // Active first, then upcoming, then past (enum order).
        final byPhase = a.phase.index.compareTo(b.phase.index);
        return byPhase != 0
            ? byPhase
            : b.budget.startDate.compareTo(a.budget.startDate);
      });
      return state.copyWith(
        items: items,
        status: state.status == BudgetSettingsStatus.loading
            ? BudgetSettingsStatus.loaded
            : null,
        overlaps: _overlaps(state.start, state.end),
      );
    },
  );

  bool _overlaps(CalendarDate start, CalendarDate end) => _budgets.any(
    (budget) =>
        !start.isAfter(budget.endDate) && !end.isBefore(budget.startDate),
  );

  void _setRange(
    Emitter<BudgetSettingsState> emit,
    CalendarDate start,
    CalendarDate end,
  ) => emit(
    state.copyWith(
      start: start,
      end: end,
      overlaps: _overlaps(start, end),
      clearFailure: true,
    ),
  );

  void _onPreset(ApplyBudgetPreset event, Emitter<BudgetSettingsState> emit) {
    final today = CalendarDate.today();
    switch (event.preset) {
      case BudgetPreset.thisMonth:
        _setRange(emit, today.yearMonth.firstDay, today.yearMonth.lastDay);
      case BudgetPreset.next30:
        _setRange(emit, today, today.addDays(_defaultSpanDays));
      case BudgetPreset.next14:
        _setRange(emit, today, today.addDays(_next14));
      case BudgetPreset.next7:
        _setRange(emit, today, today.addDays(_next7));
    }
  }

  void _onStart(ChangeBudgetStart event, Emitter<BudgetSettingsState> emit) =>
      _setRange(emit, event.date, event.date.addDays(_defaultSpanDays));

  void _onEnd(ChangeBudgetEnd event, Emitter<BudgetSettingsState> emit) =>
      _setRange(emit, state.start, event.date);

  void _onLimit(ChangeBudgetLimit event, Emitter<BudgetSettingsState> emit) =>
      emit(state.copyWith(limitText: event.text, clearFailure: true));

  Future<void> _onDeleteCategory(
    DeleteBudgetCategory event,
    Emitter<BudgetSettingsState> emit,
  ) {
    if (state.categories.length <= 1) {
      return Future.value();
    }
    return _entryPreferences.deleteCategory(
      event.category.name,
      isCustom: CategoryList.isCustomId(event.category.id),
    );
  }

  Future<void> _onDeleteMethod(
    DeleteBudgetMethod event,
    Emitter<BudgetSettingsState> emit,
  ) => _entryPreferences.deleteMethod(event.name);

  Future<void> _onSave(
    SaveBudget event,
    Emitter<BudgetSettingsState> emit,
  ) async {
    emit(
      state.copyWith(status: BudgetSettingsStatus.saving, clearFailure: true),
    );
    final result = await _saveBudgetUseCase(
      id: state.formId,
      amountMinor: state.limitMinor,
      startDate: state.start,
      endDate: state.end,
      alertThreshold: state.alertThreshold,
    );
    emit(
      result.fold(
        (failure) => state.copyWith(
          status: BudgetSettingsStatus.failure,
          failure: failure,
        ),
        (_) {
          final today = CalendarDate.today();
          final end = today.addDays(_defaultSpanDays);
          return state.copyWith(
            status: BudgetSettingsStatus.saved,
            formId: _uuid.v4(),
            limitText: '',
            alertThreshold: BudgetEntity.defaultAlertThreshold,
            showErrors: false,
            start: today,
            end: end,
            overlaps: _overlaps(today, end),
          );
        },
      ),
    );
  }

  Future<void> _onRemove(
    RemoveBudget event,
    Emitter<BudgetSettingsState> emit,
  ) async {
    final result = await _deleteBudgetUseCase(event.id);
    emit(
      result.fold(
        (failure) => state.copyWith(
          failure: failure,
          removeFailureCount: state.removeFailureCount + 1,
        ),
        (_) => state.copyWith(removedCount: state.removedCount + 1),
      ),
    );
  }
}
