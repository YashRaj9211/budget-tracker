import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import 'package:flutter_app/features/analytics/domain/entities/analytics_overview.dart';
import 'package:flutter_app/features/analytics/presentation/bloc/analytics_event.dart';
import 'package:flutter_app/features/analytics/presentation/bloc/analytics_state.dart';
import 'package:flutter_app/features/home/domain/usecases/watch_home_data_use_case.dart';

class AnalyticsBloc extends Bloc<AnalyticsEvent, AnalyticsState> {
  AnalyticsBloc({
    required AnalyticsState initialState,
    required this._watchHomeDataUseCase,
  }) : super(initialState) {
    on<WatchAnalytics>(_onWatch, transformer: restartable());
    on<ChangeAnalyticsMonth>(
      (event, emit) => emit(
        _rebuild(state.copyWith(month: state.month.addMonths(event.offset))),
      ),
    );
    on<SelectAnalyticsTab>(
      (event, emit) => emit(state.copyWith(tab: event.tab)),
    );
    on<SelectAnalyticsSource>(
      (event, emit) => emit(state.copyWith(source: event.source)),
    );
  }

  final WatchHomeDataUseCase _watchHomeDataUseCase;

  Future<void> _onWatch(
    WatchAnalytics event,
    Emitter<AnalyticsState> emit,
  ) async {
    emit(
      state.copyWith(
        status: AnalyticsStatus.loading,
        userId: event.userId,
        today: event.today,
      ),
    );
    await emit.forEach(
      _watchHomeDataUseCase(),
      onData: (data) => _rebuild(state.copyWith(data: data)),
      onError: (error, stackTrace) =>
          state.copyWith(status: AnalyticsStatus.failure),
    );
  }

  AnalyticsState _rebuild(AnalyticsState next) {
    final data = next.data;
    if (data == null) {
      return next;
    }
    return next.copyWith(
      status: AnalyticsStatus.loaded,
      overview: AnalyticsOverview.build(
        data: data,
        userId: next.userId,
        month: next.month,
        today: next.today,
      ),
    );
  }
}
