import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/group_balances.dart';
import 'package:flutter_app/core/error/failures.dart';
import 'package:flutter_app/features/ledger/domain/usecases/add_group_member_use_case.dart';
import 'package:flutter_app/features/ledger/domain/usecases/delete_expense_use_case.dart';
import 'package:flutter_app/features/ledger/domain/usecases/delete_group_use_case.dart';
import 'package:flutter_app/features/ledger/domain/usecases/leave_group_use_case.dart';
import 'package:flutter_app/features/ledger/domain/usecases/record_settlement_use_case.dart';
import 'package:flutter_app/features/ledger/domain/usecases/set_simplify_debts_use_case.dart';
import 'package:flutter_app/features/split/domain/usecases/watch_split_data_use_case.dart';
import 'package:flutter_app/features/split/presentation/bloc/group_detail_event.dart';
import 'package:flutter_app/features/split/presentation/bloc/group_detail_state.dart';

class GroupDetailBloc extends Bloc<GroupDetailEvent, GroupDetailState> {
  GroupDetailBloc({
    required this._watchSplitDataUseCase,
    required this._setSimplifyDebtsUseCase,
    required this._addGroupMemberUseCase,
    required this._recordSettlementUseCase,
    required this._leaveGroupUseCase,
    required this._deleteGroupUseCase,
    required this._deleteExpenseUseCase,
  }) : super(const GroupDetailState()) {
    on<WatchGroup>(_onWatch, transformer: restartable());
    on<ToggleSimplify>(_onToggle, transformer: droppable());
    on<AddMembers>(_onAddMembers, transformer: sequential());
    on<DeleteGroupExpense>(_onDeleteExpense, transformer: sequential());
    on<RecordPayment>(_onPayment, transformer: droppable());
    on<LeaveGroup>(_onLeave, transformer: droppable());
    on<DeleteGroup>(_onDelete, transformer: droppable());
  }

  final WatchSplitDataUseCase _watchSplitDataUseCase;
  final SetSimplifyDebtsUseCase _setSimplifyDebtsUseCase;
  final AddGroupMemberUseCase _addGroupMemberUseCase;
  final RecordSettlementUseCase _recordSettlementUseCase;
  final LeaveGroupUseCase _leaveGroupUseCase;
  final DeleteGroupUseCase _deleteGroupUseCase;
  final DeleteExpenseUseCase _deleteExpenseUseCase;

  Future<void> _onWatch(
    WatchGroup event,
    Emitter<GroupDetailState> emit,
  ) async {
    emit(GroupDetailState(me: event.me));
    await emit.forEach(
      _watchSplitDataUseCase(),
      onData: (data) {
        if (state.status == GroupDetailStatus.left) {
          return state;
        }
        for (final group in data.$1) {
          if (group.id != event.groupId) {
            continue;
          }
          final expenses =
              data.$2.where((expense) => expense.groupId == group.id).toList()
                ..sort((a, b) {
                  final byDate = b.expenseDate.compareTo(a.expenseDate);
                  return byDate != 0
                      ? byDate
                      : b.createdAt.compareTo(a.createdAt);
                });
          return state.copyWith(
            status: state.status == GroupDetailStatus.working
                ? null
                : GroupDetailStatus.loaded,
            group: group,
            expenses: expenses,
            balances: GroupBalances.compute(
              members: [for (final member in group.members) member.person],
              expenses: expenses,
            ),
          );
        }
        return state.status == GroupDetailStatus.loading ||
                state.status == GroupDetailStatus.loaded
            ? state.copyWith(status: GroupDetailStatus.notFound)
            : state;
      },
    );
  }

  Future<void> _onToggle(
    ToggleSimplify event,
    Emitter<GroupDetailState> emit,
  ) async {
    final group = state.group;
    if (group == null) {
      return;
    }
    final result = await _setSimplifyDebtsUseCase(
      groupId: group.id,
      simplify: !group.simplifyDebts,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(toggleFailureCount: state.toggleFailureCount + 1),
      ),
      (_) => emit(state.copyWith(clearFailure: true)),
    );
  }

  Future<void> _onAddMembers(
    AddMembers event,
    Emitter<GroupDetailState> emit,
  ) async {
    final group = state.group;
    if (group == null) {
      return;
    }
    for (final person in event.people) {
      final result = await _addGroupMemberUseCase(
        groupId: group.id,
        person: person,
      );
      final failure = result.fold((failure) => failure, (_) => null);
      if (failure != null) {
        emit(_actionFailed(failure));
        return;
      }
    }
    emit(state.copyWith(actionCount: state.actionCount + 1));
  }

  GroupDetailState _actionFailed(Failure failure) => state.copyWith(
    failure: failure,
    actionFailureCount: state.actionFailureCount + 1,
  );

  Future<void> _onDeleteExpense(
    DeleteGroupExpense event,
    Emitter<GroupDetailState> emit,
  ) async {
    final result = await _deleteExpenseUseCase(event.expenseId);
    emit(
      result.fold(
        _actionFailed,
        (_) => state.copyWith(actionCount: state.actionCount + 1),
      ),
    );
  }

  Future<void> _onPayment(
    RecordPayment event,
    Emitter<GroupDetailState> emit,
  ) async {
    final group = state.group;
    if (group == null) {
      return;
    }
    final result = await _recordSettlementUseCase(
      from: event.from,
      to: event.to,
      amountMinor: event.amountMinor,
      date: CalendarDate.today(),
      groupId: group.id,
    );
    emit(
      result.fold(
        _actionFailed,
        (_) => state.copyWith(actionCount: state.actionCount + 1),
      ),
    );
  }

  Future<void> _onLeave(
    LeaveGroup event,
    Emitter<GroupDetailState> emit,
  ) async {
    final group = state.group;
    if (group == null) {
      return;
    }
    emit(state.copyWith(status: GroupDetailStatus.working));
    final result = await _leaveGroupUseCase(group.id);
    emit(
      result.fold(
        (failure) =>
            state.copyWith(status: GroupDetailStatus.failure, failure: failure),
        (_) => state.copyWith(status: GroupDetailStatus.left),
      ),
    );
  }

  Future<void> _onDelete(
    DeleteGroup event,
    Emitter<GroupDetailState> emit,
  ) async {
    final group = state.group;
    if (group == null) {
      return;
    }
    emit(state.copyWith(status: GroupDetailStatus.working));
    final result = await _deleteGroupUseCase(group.id);
    emit(
      result.fold(
        (failure) =>
            state.copyWith(status: GroupDetailStatus.failure, failure: failure),
        (_) => state.copyWith(status: GroupDetailStatus.left),
      ),
    );
  }
}
