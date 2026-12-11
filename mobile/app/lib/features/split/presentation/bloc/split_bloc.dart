import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import 'package:flutter_app/features/ledger/domain/usecases/create_group_use_case.dart';
import 'package:flutter_app/features/ledger/domain/usecases/refresh_ledger_use_case.dart';
import 'package:flutter_app/features/split/domain/entities/split_overview.dart';
import 'package:flutter_app/features/split/domain/usecases/watch_split_data_use_case.dart';
import 'package:flutter_app/features/split/presentation/bloc/split_event.dart';
import 'package:flutter_app/features/split/presentation/bloc/split_state.dart';

class SplitBloc extends Bloc<SplitEvent, SplitState> {
  SplitBloc({
    required this._watchSplitDataUseCase,
    required this._refreshLedgerUseCase,
    required this._createGroupUseCase,
  }) : super(const SplitState()) {
    on<WatchSplit>(_onWatch, transformer: restartable());
    on<RefreshSplit>(_onRefresh, transformer: droppable());
    on<CreateGroup>(_onCreate, transformer: droppable());
  }

  final WatchSplitDataUseCase _watchSplitDataUseCase;
  final RefreshLedgerUseCase _refreshLedgerUseCase;
  final CreateGroupUseCase _createGroupUseCase;

  Future<void> _onWatch(WatchSplit event, Emitter<SplitState> emit) async {
    emit(state.copyWith(status: SplitStatus.loading));
    await emit.forEach(
      _watchSplitDataUseCase(),
      onData: (data) {
        final overview = SplitOverview.build(
          groups: data.$1,
          expenses: data.$2,
          userId: event.userId,
        );
        return state.copyWith(
          overview: overview,
          status: overview.groups.isEmpty
              ? SplitStatus.empty
              : SplitStatus.loaded,
        );
      },
    );
  }

  Future<void> _onRefresh(RefreshSplit event, Emitter<SplitState> emit) async {
    final result = await _refreshLedgerUseCase();
    result.fold(
      (failure) => emit(
        state.copyWith(
          failure: failure,
          status: state.overview == null ? SplitStatus.failure : null,
        ),
      ),
      (_) => emit(state.copyWith(clearFailure: true)),
    );
    if (!event.completer.isCompleted) {
      event.completer.complete();
    }
  }

  Future<void> _onCreate(CreateGroup event, Emitter<SplitState> emit) async {
    emit(state.copyWith(isCreating: true, clearFailure: true));
    final result = await _createGroupUseCase(
      name: event.name,
      description: event.description,
      me: event.me,
      members: event.members,
    );
    emit(
      result.fold(
        (failure) => state.copyWith(isCreating: false, failure: failure),
        (_) => state.copyWith(
          isCreating: false,
          createdCount: state.createdCount + 1,
        ),
      ),
    );
  }
}
