import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/error/failures.dart';
import 'package:flutter_app/features/analytics/domain/entities/history_entity.dart';
import 'package:flutter_app/features/analytics/domain/usecases/get_history_use_case.dart';

enum HistoryStatus { initial, loading, loaded, failure }

sealed class HistoryEvent extends Equatable {
  const HistoryEvent();

  @override
  List<Object?> get props => const [];
}

final class LoadHistory extends HistoryEvent {
  const LoadHistory({this.months});

  /// Keeps the current range when null.
  final int? months;

  @override
  List<Object?> get props => [months];
}

final class HistoryState extends Equatable {
  const HistoryState({
    this.status = HistoryStatus.initial,
    this.months = 6,
    this.history,
    this.failure,
  });

  final HistoryStatus status;
  final int months;
  final HistoryEntity? history;
  final Failure? failure;

  @override
  List<Object?> get props => [status, months, history, failure];
}

class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  HistoryBloc({required this._getHistoryUseCase})
    : super(const HistoryState()) {
    on<LoadHistory>(_onLoad, transformer: restartable());
  }

  final GetHistoryUseCase _getHistoryUseCase;

  Future<void> _onLoad(LoadHistory event, Emitter<HistoryState> emit) async {
    final months = event.months ?? state.months;
    emit(
      HistoryState(
        status: HistoryStatus.loading,
        months: months,
        history: state.history,
      ),
    );
    final result = await _getHistoryUseCase(months);
    emit(
      result.fold(
        (failure) => HistoryState(
          status: HistoryStatus.failure,
          months: months,
          history: state.history,
          failure: failure,
        ),
        (history) => HistoryState(
          status: HistoryStatus.loaded,
          months: months,
          history: history,
        ),
      ),
    );
  }
}
