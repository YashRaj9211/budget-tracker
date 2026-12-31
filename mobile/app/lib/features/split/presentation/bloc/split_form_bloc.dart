import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/data/entry_preferences_store.dart';
import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/entities/expense_entity.dart';
import 'package:flutter_app/core/domain/entities/group_entity.dart';
import 'package:flutter_app/core/domain/entities/person_ref.dart';
import 'package:flutter_app/core/domain/money.dart';
import 'package:flutter_app/core/utils/money_format.dart';
import 'package:flutter_app/core/domain/split_math.dart';
import 'package:flutter_app/core/error/failures.dart';
import 'package:flutter_app/core/error/result.dart';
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
  const OpenSplitForm({required this.me, this.fixedGroupId, this.editing});

  final PersonRef me;
  final String? fixedGroupId;

  /// A split expense being edited.
  final ExpenseEntity? editing;

  @override
  List<Object?> get props => [me, fixedGroupId, editing];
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

final class SelectEveryone extends SplitFormEvent {
  const SelectEveryone();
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

/// Category and payment method picked in the shared part of the form.
/// A [customCategory] exists only on this phone, so the server gets none.
final class ChangeSplitEntry extends SplitFormEvent {
  const ChangeSplitEntry({
    this.categoryId,
    this.categoryName,
    this.customCategory,
    this.account,
  });

  final String? categoryId;
  final String? categoryName;
  final String? customCategory;
  final String? account;

  @override
  List<Object?> get props => [
    categoryId,
    categoryName,
    customCategory,
    account,
  ];
}

/// Counts my own share in my budget, or leaves it out.
final class ToggleSplitBudget extends SplitFormEvent {
  const ToggleSplitBudget();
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
    this.categoryId,
    this.categoryName,
    this.customCategory,
    this.account,
    this.includeInBudget = true,
    this.editing,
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
  final String? categoryId;
  final String? categoryName;
  final String? customCategory;
  final String? account;

  /// Whether my own share counts in my budget.
  final bool includeInBudget;

  /// The split expense being edited, if any.
  final ExpenseEntity? editing;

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

  /// What I spend on this bill: my own share, 0 while it is incomplete.
  int get myShareMinor => calculation.shares[me?.id] ?? 0;

  /// What I pay for the others. It is lent, so it is never spending.
  int get lentMinor =>
      payerId == me?.id && calculation.isValid && participantIds.isNotEmpty
      ? amountMinor - myShareMinor
      : 0;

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
    String? categoryId,
    String? categoryName,
    String? customCategory,
    String? account,
    bool? includeInBudget,
    bool clearEntry = false,
    ExpenseEntity? editing,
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
    categoryId: clearEntry ? null : categoryId ?? this.categoryId,
    categoryName: clearEntry ? null : categoryName ?? this.categoryName,
    customCategory: clearEntry ? null : customCategory ?? this.customCategory,
    account: account ?? this.account,
    includeInBudget: includeInBudget ?? this.includeInBudget,
    editing: editing ?? this.editing,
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
    categoryId,
    categoryName,
    customCategory,
    account,
    includeInBudget,
    editing,
    showProblems,
    failure,
  ];
}

class SplitFormBloc extends Bloc<SplitFormEvent, SplitFormState> {
  SplitFormBloc({
    required this._watchGroupsUseCase,
    required this._watchFriendsUseCase,
    required this._saveExpenseUseCase,
    required this._entryPreferences,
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
    on<SelectEveryone>(
      (event, emit) => emit(
        state.copyWith(
          selected: {for (final person in state.candidates) person.id},
          inputs: const {},
        ),
      ),
    );
    on<ChangePayer>(
      (event, emit) => emit(state.copyWith(payerId: event.personId)),
    );
    on<ChangeSplitMethod>(
      (event, emit) => emit(state.copyWith(type: event.type, inputs: const {})),
    );
    on<ChangeShareInput>(_onShareInput);
    on<ChangeSplitEntry>(
      (event, emit) => emit(
        state.copyWith(
          clearEntry: true,
          categoryId: event.categoryId,
          categoryName: event.categoryName,
          customCategory: event.customCategory,
          account: event.account,
        ),
      ),
    );
    on<ToggleSplitBudget>(
      (event, emit) =>
          emit(state.copyWith(includeInBudget: !state.includeInBudget)),
    );
    on<SubmitSplit>(_onSubmit, transformer: droppable());
  }

  final WatchGroupsUseCase _watchGroupsUseCase;
  final WatchFriendsUseCase _watchFriendsUseCase;
  final SaveExpenseUseCase _saveExpenseUseCase;
  final EntryPreferencesStore _entryPreferences;

  Future<void> _onOpen(
    OpenSplitForm event,
    Emitter<SplitFormState> emit,
  ) async {
    final fixed = event.fixedGroupId;
    final editing = event.editing;
    emit(
      editing == null
          ? SplitFormState(
              me: event.me,
              date: CalendarDate.today(),
              payerId: event.me.id,
              groupId: fixed,
              isGroupFixed: fixed != null,
            )
          : _fromExpense(event.me, editing),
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

  /// The form filled with a saved split. Typed values are rebuilt from the
  /// saved shares; "shares" weights are the amounts relative to the smallest.
  SplitFormState _fromExpense(PersonRef me, ExpenseEntity expense) {
    final type = expense.splits.firstOrNull?.splitType ?? SplitType.equal;
    final amounts = [for (final split in expense.splits) split.amountMinor];
    final smallest = amounts
        .where((a) => a > 0)
        .fold<int>(0, (min, a) => min == 0 || a < min ? a : min);
    final inputs = <String, String>{
      for (final split in expense.splits)
        if (type == SplitType.exact)
          split.userId: MoneyFormat.editable(split.amountMinor)
        else if (type == SplitType.percentage)
          split.userId: ((split.percentageBasisPoints ?? 0) / 100)
              .toString()
              .replaceAll(RegExp(r'\.0$'), '')
        else if (type == SplitType.shares && smallest > 0)
          split.userId: (split.amountMinor / smallest).round().toString(),
    };
    return SplitFormState(
      me: me,
      date: expense.expenseDate,
      mode: expense.groupId == null ? SplitWith.friends : SplitWith.group,
      groupId: expense.groupId,
      selected: {for (final split in expense.splits) split.userId},
      payerId: expense.payer.id,
      type: type,
      inputs: inputs,
      amountText: MoneyFormat.editable(expense.amountMinor),
      description: expense.description,
      categoryId: expense.categoryId,
      includeInBudget: expense.splitOf(me.id)?.includeInBudget ?? true,
      editing: expense,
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

  /// A share already settled stays settled when the payer is unchanged.
  bool _stillPaid(String userId, String payerId) {
    final before = state.editing;
    if (before == null || before.payer.id != payerId) {
      return false;
    }
    return before.splitOf(userId)?.isPaid ?? false;
  }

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
        categoryId: state.categoryId,
        splits: [
          for (final id in ids)
            if (byId[id] case final person?)
              DraftSplit(
                person: person,
                amountMinor: calculation.shares[id] ?? 0,
                splitType: state.type,
                isPaid: id == payer.id || _stillPaid(id, payer.id),
                includeInBudget: id == me.id
                    ? state.includeInBudget
                    : state.editing?.splitOf(id)?.includeInBudget ?? true,
                percentageBasisPoints: state.type == SplitType.percentage
                    ? SplitMath.parseScaled(state.inputs[id] ?? '')
                    : null,
              ),
        ],
      ),
    );
    if (result case Success<String>(:final value)) {
      await _entryPreferences.saveEntry(
        value,
        account: state.account,
        category: state.customCategory,
      );
    }
    emit(
      result.fold(
        (failure) =>
            state.copyWith(status: SplitFormStatus.failure, failure: failure),
        (_) => state.copyWith(status: SplitFormStatus.saved),
      ),
    );
  }
}
