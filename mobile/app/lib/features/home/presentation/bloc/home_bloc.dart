import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import 'package:flutter_app/core/error/failures.dart';
import 'package:flutter_app/features/home/domain/entities/home_data.dart';
import 'package:flutter_app/features/ledger/domain/usecases/delete_expense_use_case.dart';
import 'package:flutter_app/features/home/domain/entities/home_overview.dart';
import 'package:flutter_app/features/home/domain/usecases/refresh_home_use_case.dart';
import 'package:flutter_app/features/home/domain/usecases/watch_home_data_use_case.dart';
import 'package:flutter_app/features/home/presentation/bloc/home_event.dart';
import 'package:flutter_app/features/home/presentation/bloc/home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc({
    required HomeState initialState,
    required this._watchHomeDataUseCase,
    required this._refreshHomeUseCase,
    required this._deleteExpenseUseCase,
  }) : super(initialState) {
    on<WatchHome>(_onWatch, transformer: restartable());
    on<ChangeMonth>(_onChangeMonth);
    on<ToggleBudgetFilter>(_onToggleBudgetFilter);
    on<ShowAllTransactions>(_onShowAll);
    on<RefreshHome>(_onRefresh, transformer: droppable());
    on<UpdateToday>(_onUpdateToday);
    on<DeleteHomeExpense>(_onDelete, transformer: sequential());
  }

  final WatchHomeDataUseCase _watchHomeDataUseCase;
  final RefreshHomeUseCase _refreshHomeUseCase;
  final DeleteExpenseUseCase _deleteExpenseUseCase;

  Future<void> _onDelete(
    DeleteHomeExpense event,
    Emitter<HomeState> emit,
  ) async {
    // The watched local data re-emits without the row on success.
    await _deleteExpenseUseCase(event.id);
  }

  Future<void> _onWatch(WatchHome event, Emitter<HomeState> emit) async {
    emit(
      state.copyWith(
        status: HomeStatus.loading,
        userId: event.userId,
        today: event.today,
        month: event.today.yearMonth,
      ),
    );
    await emit.forEach<HomeData>(
      _watchHomeDataUseCase(),
      onData: (data) => _rebuild(state.copyWith(data: data)),
      onError: (error, stackTrace) => state.copyWith(
        status: HomeStatus.failure,
        failure: const CacheFailure(),
      ),
    );
  }

  void _onChangeMonth(ChangeMonth event, Emitter<HomeState> emit) {
    emit(
      _rebuild(
        state.copyWith(
          month: state.month.addMonths(event.offset),
          showBudgetOnly: false,
        ),
      ),
    );
  }

  void _onToggleBudgetFilter(
    ToggleBudgetFilter event,
    Emitter<HomeState> emit,
  ) {
    if (state.overview?.activeBudget == null) {
      return;
    }
    emit(_rebuild(state.copyWith(showBudgetOnly: !state.showBudgetOnly)));
  }

  void _onShowAll(ShowAllTransactions event, Emitter<HomeState> emit) {
    emit(_rebuild(state.copyWith(showBudgetOnly: false)));
  }

  Future<void> _onRefresh(RefreshHome event, Emitter<HomeState> emit) async {
    emit(state.copyWith(isRefreshing: true, clearFailure: true));
    final result = await _refreshHomeUseCase();
    final failure = result.fold<Failure?>((failure) => failure, (_) => null);
    final next = state.copyWith(isRefreshing: false, failure: failure);
    emit(_rebuild(next));
    if (!event.completer.isCompleted) {
      event.completer.complete();
    }
  }

  void _onUpdateToday(UpdateToday event, Emitter<HomeState> emit) {
    if (event.today == state.today) {
      return;
    }
    emit(_rebuild(state.copyWith(today: event.today)));
  }

  /// Recomputes what Home shows. With no saved data and a failed refresh
  /// the screen shows the error; with saved data it keeps showing it.
  HomeState _rebuild(HomeState next) {
    final data = next.data;
    if (data == null) {
      return next.failure != null && !next.isRefreshing
          ? next.copyWith(status: HomeStatus.failure)
          : next;
    }
    final overview = HomeOverview.build(
      data: data,
      userId: next.userId,
      month: next.month,
      today: next.today,
      budgetOnly: next.showBudgetOnly,
    );
    final HomeStatus status;
    if (!next.hasSavedData && next.failure != null) {
      status = HomeStatus.failure;
    } else if (overview.days.isEmpty) {
      status = HomeStatus.empty;
    } else {
      status = HomeStatus.loaded;
    }
    return next.copyWith(
      overview: overview,
      status: status,
      showBudgetOnly: overview.activeBudget != null && next.showBudgetOnly,
    );
  }
}
