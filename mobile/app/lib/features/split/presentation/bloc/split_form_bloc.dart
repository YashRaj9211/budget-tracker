import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/entities/expense_entity.dart';
import 'package:flutter_app/core/domain/entities/group_entity.dart';
import 'package:flutter_app/core/domain/entities/person_ref.dart';
import 'package:flutter_app/core/domain/money.dart';
import 'package:flutter_app/core/domain/split_math.dart';
import 'package:flutter_app/core/error/failures.dart';
import 'package:flutter_app/core/utils/stream_combine.dart';
import 'package:flutter_app/features/friends/domain/usecases/watch_friends_use_case.dart';
import 'package:flutter_app/features/ledger/domain/entities/expense_draft.dart';
import 'package:flutter_app/features/ledger/domain/usecases/save_expense_use_case.dart';
import 'package:flutter_app/features/ledger/domain/usecases/watch_groups_use_case.dart';

enum SplitWith { group, friends }

enum SplitFormStatus { editing, saving, saved, failure }

sealed class SplitFormEvent extends Equatable {
  const SplitFormEvent();

  @override
  List<Object?> get props => const [];
}

/// [fixedGroupId] fixes the group (opened from a group).
final class OpenSplitForm extends SplitFormEvent {
  const OpenSplitForm({required this.me, this.fixedGroupId});

  final PersonRef me;
  final String? fixedGroupId;

  @override
  List<Object?> get props => [me, fixedGroupId];
}

final class ChangeSplitAmount extends SplitFormEvent {
  const ChangeSplitAmount(this.text);

  final String text;

  @override
  List<Object?> get props => [text];
}

final class ChangeSplitDescription extends SplitFormEvent {
  const ChangeSplitDescription(this.text);

  final String text;

  @override
  List<Object?> get props => [text];
}

final class ChangeSplitDate extends SplitFormEvent {
  const ChangeSplitDate(this.date);

  final CalendarDate date;

  @override
  List<Object?> get props => [date];
}

final class ChangeSplitWith extends SplitFormEvent {
  const ChangeSplitWith(this.mode);

  final SplitWith mode;

  @override
  List<Object?> get props => [mode];
}

final class SelectSplitGroup extends SplitFormEvent {
  const SelectSplitGroup(this.groupId);

  final String groupId;

  @override
  List<Object?> get props => [groupId];
}

final class TogglePerson extends SplitFormEvent {
  const TogglePerson(this.personId);

  final String personId;

  @override
  List<Object?> get props => [personId];
}

final class ChangePayer extends SplitFormEvent {
  const ChangePayer(this.personId);

  final String personId;

  @override
  List<Object?> get props => [personId];
}

/// Changing the method clears the typed values.
final class ChangeSplitMethod extends SplitFormEvent {
  const ChangeSplitMethod(this.type);

  final SplitType type;

  @override
  List<Object?> get props => [type];
}

final class ChangeShareInput extends SplitFormEvent {
  const ChangeShareInput({required this.personId, required this.text});

  final String personId;
  final String text;

  @override
  List<Object?> get props => [personId, text];
}

final class SubmitSplit extends SplitFormEvent {
  const SubmitSplit();
}

final class SplitFormState extends Equatable {
  const SplitFormState({
    this.status = SplitFormStatus.editing,
    this.me,
    this.mode = SplitWith.group,
    this.groups = const [],
    this.friends = const [],
    this.groupId,
    this.isGroupFixed = false,
    this.selected = const {},
    this.payerId = '',
    this.type = SplitType.equal,
    this.inputs = const {},
    this.amountText = '',
    this.description = '',
    this.date,
    this.showProblems = false,
    this.failure,
  });

  final SplitFormStatus status;
  final PersonRef? me;
  final SplitWith mode;
  final List<GroupEntity> groups;
  final List<PersonRef> friends;
  final String? groupId;
  final bool isGroupFixed;
  final Set<String> selected;
  final String payerId;
  final SplitType type;
  final Map<String, String> inputs;
  final String amountText;
  final String description;
  final CalendarDate? date;

  /// Set after the first submit, so "Enter an amount first" is not shown
  /// before the user tries.
  final bool showProblems;
  final Failure? failure;

  GroupEntity? get group {
    for (final candidate in groups) {
      if (candidate.id == groupId) {
        return candidate;
      }
    }
    return null;
  }

  /// People who can be picked in the current mode, including me.
  List<PersonRef> get candidates {
    final self = me;
    if (self == null) {
      return const [];
    }
    return mode == SplitWith.group
        ? [for (final member in group?.members ?? const []) member.person]
        : [self, ...friends];
  }

  int get amountMinor {
    try {
      return Money.parsePaise(amountText.trim());
    } on FormatException {
      return 0;
    }
  }

  List<String> get participantIds => [
    for (final person in candidates)
      if (selected.contains(person.id)) person.id,
  ];

  SplitCalculation get calculation => SplitMath.calculate(
    totalMinor: amountMinor,
    type: type,
    participantIds: participantIds,
    inputs: inputs,
  );

  SplitFormState copyWith({
    SplitFormStatus? status,
    PersonRef? me,
    SplitWith? mode,
    List<GroupEntity>? groups,
    List<PersonRef>? friends,
    String? groupId,
    bool? isGroupFixed,
    Set<String>? selected,
    String? payerId,
    SplitType? type,
    Map<String, String>? inputs,
    String? amountText,
    String? description,
    CalendarDate? date,
    bool? showProblems,
    Failure? failure,
    bool clearFailure = false,
  }) => SplitFormState(
    status: status ?? this.status,
    me: me ?? this.me,
    mode: mode ?? this.mode,
    groups: groups ?? this.groups,
    friends: friends ?? this.friends,
    groupId: groupId ?? this.groupId,
    isGroupFixed: isGroupFixed ?? this.isGroupFixed,
    selected: selected ?? this.selected,
    payerId: payerId ?? this.payerId,
    type: type ?? this.type,
    inputs: inputs ?? this.inputs,
    amountText: amountText ?? this.amountText,
    description: description ?? this.description,
    date: date ?? this.date,
    showProblems: showProblems ?? this.showProblems,
    failure: clearFailure ? null : failure ?? this.failure,
  );

  @override
  List<Object?> get props => [
    status,
    me,
    mode,
    groups,
    friends,
    groupId,
    isGroupFixed,
    selected,
    payerId,
    type,
    inputs,
    amountText,
    description,
    date,
    showProblems,
    failure,
  ];
}

class SplitFormBloc extends Bloc<SplitFormEvent, SplitFormState> {
  SplitFormBloc({
    required this._watchGroupsUseCase,
    required this._watchFriendsUseCase,
    required this._saveExpenseUseCase,
  }) : super(const SplitFormState()) {
    on<OpenSplitForm>(_onOpen, transformer: restartable());
    on<ChangeSplitAmount>(
      (event, emit) =>
          emit(state.copyWith(amountText: event.text, clearFailure: true)),
    );
    on<ChangeSplitDescription>(
      (event, emit) => emit(state.copyWith(description: event.text)),
    );
    on<ChangeSplitDate>(
      (event, emit) => emit(state.copyWith(date: event.date)),
    );
    on<ChangeSplitWith>(_onChangeMode);
    on<SelectSplitGroup>(_onSelectGroup);
    on<TogglePerson>(_onToggle);
    on<ChangePayer>(
      (event, emit) => emit(state.copyWith(payerId: event.personId)),
    );
    on<ChangeSplitMethod>(
      (event, emit) => emit(state.copyWith(type: event.type, inputs: const {})),
    );
    on<ChangeShareInput>(_onShareInput);
    on<SubmitSplit>(_onSubmit, transformer: droppable());
  }

  final WatchGroupsUseCase _watchGroupsUseCase;
  final WatchFriendsUseCase _watchFriendsUseCase;
  final SaveExpenseUseCase _saveExpenseUseCase;

  Future<void> _onOpen(
    OpenSplitForm event,
    Emitter<SplitFormState> emit,
  ) async {
    final fixed = event.fixedGroupId;
    emit(
      SplitFormState(
        me: event.me,
        date: CalendarDate.today(),
        payerId: event.me.id,
        groupId: fixed,
        isGroupFixed: fixed != null,
      ),
    );
    await emit.forEach(
      _combine(),
      onData: (data) {
        final groups = data.$1;
        var next = state.copyWith(groups: groups, friends: data.$2);
        if (next.groupId == null &&
            next.mode == SplitWith.group &&
            groups.isNotEmpty) {
          next = _withGroup(next, groups.first.id);
        } else if (next.selected.isEmpty && next.group != null) {
          next = _withGroup(next, next.group?.id ?? '');
        }
        return next;
      },
    );
  }

  Stream<(List<GroupEntity>, List<PersonRef>)> _combine() => combineLatest2(
    _watchGroupsUseCase(),
    _watchFriendsUseCase().map(
      (friends) => [for (final friend in friends) friend.person],
    ),
  );

  /// Everyone is selected in group mode (`05-screens.md`).
  SplitFormState _withGroup(SplitFormState from, String groupId) {
    GroupEntity? target;
    for (final candidate in from.groups) {
      if (candidate.id == groupId) {
        target = candidate;
      }
    }
    return from.copyWith(
      groupId: groupId,
      selected: {
        for (final member in target?.members ?? const []) member.userId,
      },
      inputs: const {},
      payerId: from.me?.id,
    );
  }

  void _onChangeMode(ChangeSplitWith event, Emitter<SplitFormState> emit) {
    if (state.isGroupFixed) {
      return;
    }
    final me = state.me;
    if (event.mode == SplitWith.group) {
      final id =
          state.groupId ??
          (state.groups.isEmpty ? null : state.groups.first.id);
      emit(_withGroup(state.copyWith(mode: SplitWith.group), id ?? ''));
      return;
    }
    emit(
      state.copyWith(
        mode: SplitWith.friends,
        selected: {
          ?me?.id,
          if (state.friends.length == 1) state.friends.first.id,
        },
        inputs: const {},
        payerId: me?.id,
      ),
    );
  }

  void _onSelectGroup(SelectSplitGroup event, Emitter<SplitFormState> emit) =>
      emit(_withGroup(state, event.groupId));

  void _onToggle(TogglePerson event, Emitter<SplitFormState> emit) {
    final next = {...state.selected};
    if (!next.remove(event.personId)) {
      next.add(event.personId);
    }
    emit(state.copyWith(selected: next, inputs: const {}));
  }

  void _onShareInput(ChangeShareInput event, Emitter<SplitFormState> emit) =>
      emit(
        state.copyWith(inputs: {...state.inputs, event.personId: event.text}),
      );

  Future<void> _onSubmit(
    SubmitSplit event,
    Emitter<SplitFormState> emit,
  ) async {
    final me = state.me;
    final date = state.date;
    if (me == null || date == null) {
      return;
    }
    final calculation = state.calculation;
    final ids = state.participantIds;
    final friendsMode = state.mode == SplitWith.friends;
    final others = ids.where((id) => id != state.payerId);
    final iAmIn = state.payerId == me.id || ids.contains(me.id);
    final needsOthers = friendsMode && others.isEmpty;
    if (!calculation.isValid || needsOthers || (friendsMode && !iAmIn)) {
      emit(state.copyWith(showProblems: true));
      return;
    }
    final byId = {for (final person in state.candidates) person.id: person};
    final payer = byId[state.payerId] ?? me;
    emit(state.copyWith(status: SplitFormStatus.saving, clearFailure: true));
    final result = await _saveExpenseUseCase(
      ExpenseDraft(
        type: ExpenseType.split,
        amountMinor: state.amountMinor,
        description: state.description,
        expenseDate: date,
        payer: payer,
        groupId: friendsMode ? null : state.groupId,
        includeInBudget: true,
        splits: [
          for (final id in ids)
            if (byId[id] case final person?)
              DraftSplit(
                person: person,
                amountMinor: calculation.shares[id] ?? 0,
                splitType: state.type,
                isPaid: id == payer.id,
                percentageBasisPoints: state.type == SplitType.percentage
                    ? SplitMath.parseScaled(state.inputs[id] ?? '')
                    : null,
              ),
        ],
      ),
    );
    emit(
      result.fold(
        (failure) =>
            state.copyWith(status: SplitFormStatus.failure, failure: failure),
        (_) => state.copyWith(status: SplitFormStatus.saved),
      ),
    );
  }
}
