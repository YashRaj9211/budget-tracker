import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/domain/entities/group_entity.dart';
import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/features/split/presentation/widgets/pill_select.dart';
import 'package:flutter_app/core/constants/app_durations.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/domain/entities/expense_entity.dart';
import 'package:flutter_app/core/domain/entities/person_ref.dart';
import 'package:flutter_app/core/domain/split_math.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/utils/money_format.dart';
import 'package:flutter_app/features/split/presentation/bloc/split_form_bloc.dart';
import 'package:flutter_app/l10n/generated/app_localizations.dart';

/// The message under the form while the split can't be saved, or null.
String? splitProblemText(AppLocalizations l10n, SplitFormState state) {
  if (!state.showProblems) {
    return null;
  }
  final calculation = state.calculation;
  final problem = calculation.problem;
  if (problem == null) {
    return state.mode == SplitWith.friends && state.participantIds.length < 2
        ? l10n.splitChooseWho
        : null;
  }
  return switch (problem) {
    SplitProblem.amountMissing => l10n.splitProblemAmount,
    SplitProblem.nobodySelected => l10n.splitNobodySelected,
    SplitProblem.exactMissing => l10n.splitProblemExactMissing,
    SplitProblem.exactUnderAssigned => l10n.splitProblemExactUnder(
      MoneyFormat.exact(calculation.differenceMinor.abs()),
    ),
    SplitProblem.exactOverAssigned => l10n.splitProblemExactOver(
      MoneyFormat.exact(calculation.differenceMinor.abs()),
    ),
    SplitProblem.percentMissing => l10n.splitProblemPercentMissing,
    SplitProblem.percentNotHundred => l10n.splitProblemPercentTotal(
      (calculation.percentTotalBasisPoints / SplitMath.scale).toString(),
    ),
    SplitProblem.sharesNotPositive => l10n.splitProblemShares,
    SplitProblem.tooSmall => l10n.splitProblemTooSmall,
  };
}

/// People shown as chips before a search box is needed.
const int _searchFrom = 10;

/// `SplitSummary.tsx` + `SplitExpenseFields.tsx`: one line saying how the
/// bill is divided, and the fields to change it.
class SplitFormBody extends StatefulWidget {
  const SplitFormBody({super.key});

  @override
  State<SplitFormBody> createState() => _SplitFormBodyState();
}

class _SplitFormBodyState extends State<SplitFormBody> {
  bool _expanded = false;

  /// We can't guess who to split with, so the details stay open.
  static bool _needsTarget(SplitFormState state) {
    if (state.mode == SplitWith.group) {
      return state.group == null;
    }
    if (state.friends.isEmpty) {
      return true;
    }
    final ids = state.participantIds;
    return ids.isEmpty || (ids.length == 1 && ids.first == state.payerId);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return BlocBuilder<SplitFormBloc, SplitFormState>(
      builder: (context, state) {
        final open = _expanded || _needsTarget(state);
        final (title, detail) = _describe(l10n, state);
        return Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppSize.radius_20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(AppSize.radius_20),
                onTap: () => setState(() => _expanded = !open),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSize.padding_16,
                    vertical: AppSize.padding_12,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: AppSize.width_36,
                        height: AppSize.height_36,
                        decoration: BoxDecoration(
                          color: colors.card,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          LucideIcons.users,
                          size: AppSize.icon_16,
                          color: colors.text,
                        ),
                      ),
                      const SizedBox(width: AppSize.space_12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppFontStyles.appFont(
                                fontSize: AppSize.fontSize_14,
                                fontWeight: FontWeight.w500,
                                color: colors.text,
                              ),
                            ),
                            Text(
                              detail,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppFontStyles.appFont(
                                fontSize: AppSize.fontSize_12,
                                color: colors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSize.space_8),
                      Text(
                        open ? l10n.splitDone : l10n.splitChange,
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_12,
                          fontWeight: FontWeight.w500,
                          color: colors.fg,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              AnimatedSize(
                duration: AppDurations.medium,
                alignment: Alignment.topCenter,
                child: open
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSize.padding_12,
                          AppSize.padding_4,
                          AppSize.padding_12,
                          AppSize.padding_16,
                        ),
                        child: _Fields(state: state),
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Title and detail line of the summary.
  static (String, String) _describe(
    AppLocalizations l10n,
    SplitFormState state,
  ) {
    final me = state.me?.id;
    final selected = [
      for (final person in state.candidates)
        if (state.selected.contains(person.id)) person,
    ];
    final others = [
      for (final person in selected)
        if (person.id != me) person.displayName,
    ];
    final String title;
    if (state.mode == SplitWith.group) {
      title = state.group?.name ?? l10n.splitChooseGroup;
    } else if (others.isEmpty) {
      title = l10n.splitChooseWho;
    } else if (others.length == 1) {
      title = others.first;
    } else if (others.length == 2) {
      title = l10n.splitTwoNames(others[0], others[1]);
    } else {
      title = l10n.splitManyNames(others[0], others[1], others.length - 2);
    }
    if (_needsTarget(state)) {
      return (title, _targetText(l10n, state));
    }
    PersonRef? payer;
    for (final person in state.candidates) {
      if (person.id == state.payerId) {
        payer = person;
      }
    }
    final paidBy = payer == null || payer.id == me
        ? l10n.splitPaidByYou
        : l10n.splitPaidByName(payer.displayName);
    final ids = state.participantIds;
    if (ids.isEmpty) {
      return (title, '$paidBy · ${l10n.splitNotSplit}');
    }
    final method = switch (state.type) {
      SplitType.equal => l10n.splitByEqual,
      SplitType.exact => l10n.splitByExact,
      SplitType.percentage => l10n.splitByPercent,
      SplitType.shares => l10n.splitByShares,
    };
    final calculation = state.calculation;
    final share = calculation.shares.values.firstOrNull;
    final tail =
        state.type == SplitType.equal && calculation.isValid && share != null
        ? l10n.splitEachShare(MoneyFormat.amount(share))
        : (ids.length == 1
              ? l10n.splitOnePerson
              : l10n.splitPeopleCount(ids.length));
    return (title, '$paidBy · $method · $tail');
  }

  static String _targetText(AppLocalizations l10n, SplitFormState state) {
    if (state.mode == SplitWith.group) {
      return l10n.splitNoGroups;
    }
    return state.friends.isEmpty ? l10n.splitNoFriends : l10n.splitChooseWho;
  }
}

class _Fields extends StatefulWidget {
  const _Fields({required this.state});

  final SplitFormState state;

  @override
  State<_Fields> createState() => _FieldsState();
}

class _FieldsState extends State<_Fields> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final bloc = context.read<SplitFormBloc>();
    final state = widget.state;
    final people = state.candidates;
    final everyone = state.participantIds.length == people.length;
    final query = _search.trim().toLowerCase();
    final shown = query.isEmpty
        ? people
        : [
            for (final person in people)
              if (person.displayName.toLowerCase().contains(query)) person,
          ];
    final selectedPeople = [
      for (final person in people)
        if (state.selected.contains(person.id)) person,
    ];
    final calculation = state.calculation;
    final problem = splitProblemText(l10n, state);
    final visibleError =
        state.amountMinor > 0 || state.mode == SplitWith.friends
        ? problem
        : null;
    final hint = switch (state.type) {
      SplitType.equal => l10n.splitHintEqual,
      SplitType.exact => l10n.splitHintExact,
      SplitType.percentage => l10n.splitHintPercent,
      SplitType.shares => l10n.splitHintShares,
    };
    String nameOf(PersonRef person) =>
        person.id == state.me?.id ? l10n.youLabel : person.displayName;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!state.isGroupFixed) ...[
          _PillTabs<SplitWith>(
            selected: state.mode,
            tabs: [
              (SplitWith.group, l10n.splitWithGroup, LucideIcons.layers),
              (SplitWith.friends, l10n.splitWithFriends, LucideIcons.users),
            ],
            onChanged: (mode) {
              setState(() => _search = '');
              bloc.add(ChangeSplitWith(mode));
            },
          ),
          const SizedBox(height: AppSize.space_16),
        ],
        if (state.mode == SplitWith.group && !state.isGroupFixed) ...[
          _Label(l10n.splitGroupLabel),
          if (state.groups.isEmpty)
            _Note(l10n.splitNoGroups)
          else
            PillSelect(
              value: state.groupId,
              placeholder: l10n.splitSelectGroup,
              options: [
                for (final GroupEntity group in state.groups)
                  (group.id, group.name),
              ],
              onChanged: (id) => bloc.add(SelectSplitGroup(id)),
            ),
          const SizedBox(height: AppSize.space_16),
        ],
        Row(
          children: [
            Expanded(
              child: _Label(
                state.mode == SplitWith.friends
                    ? l10n.splitWithLabel
                    : l10n.splitSharedBy,
                bottom: 0,
              ),
            ),
            if (state.mode == SplitWith.group && people.length > 1 && !everyone)
              InkWell(
                onTap: () => bloc.add(const SelectEveryone()),
                child: Text(
                  l10n.splitSelectEveryone,
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_11,
                    fontWeight: FontWeight.w500,
                    color: colors.fg,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSize.space_6),
        if (people.length >= _searchFrom)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSize.padding_8),
            child: Container(
              height: AppSize.height_36,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSize.padding_14,
              ),
              decoration: BoxDecoration(
                color: colors.card,
                borderRadius: BorderRadius.circular(AppSize.radius_full),
              ),
              child: Row(
                children: [
                  Icon(
                    LucideIcons.search,
                    size: AppSize.icon_14,
                    color: colors.textMuted,
                  ),
                  const SizedBox(width: AppSize.space_8),
                  Expanded(
                    child: TextField(
                      onChanged: (text) => setState(() => _search = text),
                      style: AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_12,
                        color: colors.text,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        hintText: l10n.splitFindPerson,
                        hintStyle: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_12,
                          color: colors.textMuted,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (people.isEmpty)
          _Note(
            state.mode == SplitWith.friends && state.friends.isEmpty
                ? l10n.splitNoFriends
                : l10n.splitNoOneYet,
          )
        else
          Wrap(
            spacing: AppSize.space_6,
            runSpacing: AppSize.space_6,
            children: [
              for (final person in shown)
                _PersonChip(
                  label: nameOf(person),
                  isSelected: state.selected.contains(person.id),
                  onTap: () => bloc.add(TogglePerson(person.id)),
                ),
            ],
          ),
        if (state.mode == SplitWith.group &&
            people.isNotEmpty &&
            state.selected.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AppSize.padding_6),
            child: Text(
              l10n.splitNoMembersNote,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_11,
                color: colors.textMuted,
              ).copyWith(fontStyle: FontStyle.italic),
            ),
          ),
        const SizedBox(height: AppSize.space_16),
        _Label(l10n.splitPaidBy, icon: LucideIcons.user),
        PillSelect(
          value: people.any((person) => person.id == state.payerId)
              ? state.payerId
              : null,
          placeholder: l10n.splitSelectPerson,
          options: [for (final person in people) (person.id, nameOf(person))],
          onChanged: (id) => bloc.add(ChangePayer(id)),
        ),
        if (state.selected.isNotEmpty) ...[
          const SizedBox(height: AppSize.space_16),
          _Label(l10n.splitMethodLabel),
          _PillTabs<SplitType>(
            selected: state.type,
            tabs: [
              (SplitType.equal, l10n.methodEqual, null),
              (SplitType.exact, l10n.methodExact, null),
              (SplitType.percentage, l10n.methodPercent, null),
              (SplitType.shares, l10n.methodShares, null),
            ],
            onChanged: (type) => bloc.add(ChangeSplitMethod(type)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSize.padding_4,
              AppSize.padding_4,
              AppSize.padding_4,
              0,
            ),
            child: Text(
              hint,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_11,
                color: colors.textMuted,
              ),
            ),
          ),
          if (state.type != SplitType.equal) ...[
            const SizedBox(height: AppSize.space_8),
            for (final person in selectedPeople)
              _ShareRow(
                key: ValueKey('${state.type.name}-${person.id}'),
                name: nameOf(person),
                type: state.type,
                shareMinor: calculation.shares[person.id],
                onChanged: (text) =>
                    bloc.add(ChangeShareInput(personId: person.id, text: text)),
              ),
          ],
        ],
        if (visibleError != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSize.padding_12),
            child: Text(
              visibleError,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_12,
                fontWeight: FontWeight.w500,
                color: AppColors.amber800,
              ),
            ),
          ),
      ],
    );
  }
}

/// A white pill with the active choice in ink (`bg-card p-1 rounded-full`).
class _PillTabs<T> extends StatelessWidget {
  const _PillTabs({
    required this.selected,
    required this.tabs,
    required this.onChanged,
  });

  final T selected;
  final List<(T, String, IconData?)> tabs;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSize.padding_4),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppSize.radius_full),
      ),
      child: Row(
        children: [
          for (final (value, label, icon) in tabs)
            Expanded(
              child: Semantics(
                button: true,
                selected: value == selected,
                child: Material(
                  color: value == selected ? colors.ink : AppColors.transparent,
                  shape: const StadiumBorder(),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: () => onChanged(value),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: AppSize.height_36,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (icon != null) ...[
                            Icon(
                              icon,
                              size: AppSize.icon_14,
                              color: value == selected
                                  ? colors.textOnInk
                                  : colors.textMuted,
                            ),
                            const SizedBox(width: AppSize.space_6),
                          ],
                          Flexible(
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppFontStyles.appFont(
                                fontSize: AppSize.fontSize_12,
                                fontWeight: FontWeight.w500,
                                color: value == selected
                                    ? colors.textOnInk
                                    : colors.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PersonChip extends StatelessWidget {
  const _PersonChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = isSelected ? colors.textOnInk : colors.textMuted;
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected ? colors.ink : colors.card,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSize.height_36),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSize.padding_14,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isSelected) ...[
                    Icon(
                      LucideIcons.check,
                      size: AppSize.icon_14,
                      color: foreground,
                    ),
                    const SizedBox(width: AppSize.space_6),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_12,
                        fontWeight: FontWeight.w500,
                        color: foreground,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One person's typed value: name and computed share on the left, the
/// input and its unit on the right.
class _ShareRow extends StatefulWidget {
  const _ShareRow({
    super.key,
    required this.name,
    required this.type,
    required this.shareMinor,
    required this.onChanged,
  });

  final String name;
  final SplitType type;
  final int? shareMinor;
  final ValueChanged<String> onChanged;

  @override
  State<_ShareRow> createState() => _ShareRowState();
}

class _ShareRowState extends State<_ShareRow> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.type == SplitType.shares ? '1' : '',
  );

  @override
  void initState() {
    super.initState();
    if (widget.type == SplitType.shares) {
      // The web starts every share at 1.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          widget.onChanged('1');
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final hint = switch (widget.type) {
      SplitType.exact => l10n.splitInputExact,
      SplitType.percentage => l10n.splitInputPercent,
      _ => l10n.splitInputShares,
    };
    final unit = switch (widget.type) {
      SplitType.exact => MoneyFormat.symbol,
      SplitType.percentage => '%',
      _ => '×',
    };
    final share = widget.shareMinor;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSize.padding_6),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSize.padding_12,
          vertical: AppSize.padding_8,
        ),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(AppSize.radius_16),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFontStyles.appFont(
                      fontSize: AppSize.fontSize_14,
                      fontWeight: FontWeight.w500,
                      color: colors.text,
                    ),
                  ),
                  if (share != null && widget.type != SplitType.exact)
                    Text(
                      MoneyFormat.amount(share),
                      style: AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_11,
                        color: colors.textMuted,
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(
              width: AppSize.width_96,
              child: TextField(
                controller: _controller,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
                textAlign: TextAlign.end,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_14,
                  fontWeight: FontWeight.w500,
                  color: colors.text,
                ),
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_14,
                    color: colors.textMuted,
                  ),
                  isDense: true,
                  filled: true,
                  fillColor: colors.surface,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSize.padding_12,
                    vertical: AppSize.padding_8,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSize.radius_full),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: widget.onChanged,
              ),
            ),
            SizedBox(
              width: AppSize.width_24,
              child: Text(
                unit,
                textAlign: TextAlign.center,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_12,
                  fontWeight: FontWeight.w500,
                  color: colors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text, {this.icon, this.bottom = AppSize.padding_6});

  final String text;
  final IconData? icon;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: AppSize.icon_12, color: colors.textMuted),
            const SizedBox(width: AppSize.space_4),
          ],
          Text(
            text,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_12,
              fontWeight: FontWeight.w500,
              color: colors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSize.padding_12),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppSize.radius_16),
      ),
      child: Text(
        text,
        style: AppFontStyles.appFont(
          fontSize: AppSize.fontSize_12,
          color: colors.textMuted,
        ),
      ),
    );
  }
}
