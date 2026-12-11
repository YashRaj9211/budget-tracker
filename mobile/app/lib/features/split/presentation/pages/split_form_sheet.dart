import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_bottom_sheet.dart';
import 'package:flutter_app/common_components/common_button.dart';
import 'package:flutter_app/common_components/common_segmented_tabs.dart';
import 'package:flutter_app/common_components/common_snackbar.dart';
import 'package:flutter_app/common_components/common_text_field.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/domain/entities/expense_entity.dart';
import 'package:flutter_app/core/domain/entities/person_ref.dart';
import 'package:flutter_app/core/domain/split_math.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/extensions/failure_message_extension.dart';
import 'package:flutter_app/core/utils/money_format.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_app/features/split/presentation/bloc/split_form_bloc.dart';
import 'package:flutter_app/injection_container.dart';
import 'package:flutter_app/l10n/generated/app_localizations.dart';

/// Add-expense sheet in split mode. With [fixedGroupId] the group is fixed
/// and the group / friends switch is hidden.
abstract final class SplitFormSheet {
  static Future<void> show(BuildContext context, {String? fixedGroupId}) {
    final user = context.read<AuthBloc>().state.user;
    if (user == null) {
      return Future.value();
    }
    final me = PersonRef(id: user.id, name: user.name, username: user.username);
    return CommonBottomSheet.show<void>(
      context,
      builder: (_) => BlocProvider(
        create: (_) =>
            sl<SplitFormBloc>()
              ..add(OpenSplitForm(me: me, fixedGroupId: fixedGroupId)),
        child: const _SplitFormView(),
      ),
    );
  }
}

class _SplitFormView extends StatefulWidget {
  const _SplitFormView();

  @override
  State<_SplitFormView> createState() => _SplitFormViewState();
}

class _SplitFormViewState extends State<_SplitFormView> {
  final _amount = TextEditingController();
  final _description = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    super.dispose();
  }

  String? _problemText(AppLocalizations l10n, SplitFormState state) {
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return BlocConsumer<SplitFormBloc, SplitFormState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == SplitFormStatus.saved) {
          Navigator.of(context).pop();
        } else if (state.status == SplitFormStatus.failure) {
          CommonSnackbar.show(
            context,
            message: state.failure?.message(l10n) ?? l10n.errorUnexpected,
            isError: true,
          );
        }
      },
      builder: (context, state) {
        final bloc = context.read<SplitFormBloc>();
        final problem = _problemText(l10n, state);
        final people = state.candidates;
        final byId = {for (final person in people) person.id: person};
        final selectedPeople = [
          for (final person in people)
            if (state.selected.contains(person.id)) person,
        ];
        final calculation = state.calculation;
        return CommonSheetLayout(
          title: state.isGroupFixed
              ? l10n.groupExpenseTitle
              : l10n.splitFormTitle,
          footer: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (problem != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSize.padding_12),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSize.padding_12),
                    decoration: BoxDecoration(
                      color: colors.dangerSoft,
                      borderRadius: BorderRadius.circular(AppSize.radius_16),
                    ),
                    child: Text(
                      problem,
                      style: AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_12,
                        fontWeight: FontWeight.w500,
                        color: colors.danger,
                      ),
                    ),
                  ),
                ),
              CommonButton(
                label: l10n.splitAddButton,
                isUppercase: false,
                isLoading: state.status == SplitFormStatus.saving,
                onPressed: () => bloc.add(const SubmitSplit()),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CommonTextField(
                label: l10n.amountLabel,
                controller: _amount,
                hintText: '0.00',
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
                onChanged: (text) => bloc.add(ChangeSplitAmount(text)),
              ),
              const SizedBox(height: AppSize.space_16),
              CommonTextField(
                label: l10n.descriptionLabel,
                trailingLabel: l10n.optionalSuffix,
                controller: _description,
                hintText: l10n.descriptionHint,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (text) => bloc.add(ChangeSplitDescription(text)),
              ),
              const SizedBox(height: AppSize.space_16),
              if (!state.isGroupFixed) ...[
                _Label(l10n.splitWithLabel),
                CommonSegmentedTabs<SplitWith>(
                  selected: state.mode,
                  tabs: [
                    (SplitWith.group, l10n.splitWithGroup),
                    (SplitWith.friends, l10n.splitWithFriends),
                  ],
                  onChanged: (mode) => bloc.add(ChangeSplitWith(mode)),
                ),
                const SizedBox(height: AppSize.space_16),
              ],
              if (state.mode == SplitWith.group && !state.isGroupFixed) ...[
                if (state.groups.isEmpty)
                  _Hint(l10n.splitNoGroups)
                else
                  Wrap(
                    spacing: AppSize.space_8,
                    runSpacing: AppSize.space_8,
                    children: [
                      for (final group in state.groups)
                        _Choice(
                          label: group.name,
                          isSelected: group.id == state.groupId,
                          onTap: () => bloc.add(SelectSplitGroup(group.id)),
                        ),
                    ],
                  ),
                const SizedBox(height: AppSize.space_16),
              ],
              if (state.mode == SplitWith.friends && state.friends.isEmpty)
                _Hint(l10n.splitNoFriends)
              else if (people.isNotEmpty) ...[
                _Label(l10n.splitPeopleLabel),
                Wrap(
                  spacing: AppSize.space_8,
                  runSpacing: AppSize.space_8,
                  children: [
                    for (final person in people)
                      _Choice(
                        label: person.id == state.me?.id
                            ? l10n.youLabel
                            : person.displayName,
                        isSelected: state.selected.contains(person.id),
                        onTap: () => bloc.add(TogglePerson(person.id)),
                      ),
                  ],
                ),
                const SizedBox(height: AppSize.space_16),
                _Label(l10n.splitPaidBy),
                Wrap(
                  spacing: AppSize.space_8,
                  runSpacing: AppSize.space_8,
                  children: [
                    for (final person in people)
                      _Choice(
                        label: person.id == state.me?.id
                            ? l10n.youLabel
                            : person.displayName,
                        isSelected: person.id == state.payerId,
                        onTap: () => bloc.add(ChangePayer(person.id)),
                      ),
                  ],
                ),
                const SizedBox(height: AppSize.space_16),
                _Label(l10n.splitMethodLabel),
                CommonSegmentedTabs<SplitType>(
                  selected: state.type,
                  tabs: [
                    (SplitType.equal, l10n.methodEqual),
                    (SplitType.exact, l10n.methodExact),
                    (SplitType.percentage, l10n.methodPercent),
                    (SplitType.shares, l10n.methodShares),
                  ],
                  onChanged: (type) => bloc.add(ChangeSplitMethod(type)),
                ),
                const SizedBox(height: AppSize.space_12),
                if (state.type == SplitType.equal)
                  _Hint(
                    '${l10n.splitSummaryEqual(byId[state.payerId]?.firstName ?? '')}'
                    '${calculation.isValid && selectedPeople.isNotEmpty ? ' · ${l10n.splitShareHint(MoneyFormat.exact(calculation.shares.values.first))}' : ''}',
                  )
                else
                  for (final person in selectedPeople)
                    _ShareRow(
                      key: ValueKey('${state.type.name}-${person.id}'),
                      person: person,
                      type: state.type,
                      shareMinor: calculation.shares[person.id],
                      isMe: person.id == state.me?.id,
                    ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// One person's typed value; owns its controller.
class _ShareRow extends StatefulWidget {
  const _ShareRow({
    super.key,
    required this.person,
    required this.type,
    required this.shareMinor,
    required this.isMe,
  });

  final PersonRef person;
  final SplitType type;
  final int? shareMinor;
  final bool isMe;

  @override
  State<_ShareRow> createState() => _ShareRowState();
}

class _ShareRowState extends State<_ShareRow> {
  final _controller = TextEditingController();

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
    final share = widget.shareMinor;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSize.padding_8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              widget.isMe ? l10n.youLabel : widget.person.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_14,
                fontWeight: FontWeight.w500,
                color: colors.text,
              ),
            ),
          ),
          if (share != null && widget.type != SplitType.exact)
            Padding(
              padding: const EdgeInsets.only(right: AppSize.padding_8),
              child: Text(
                MoneyFormat.exact(share),
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_12,
                  color: colors.textMuted,
                ),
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
              decoration: InputDecoration(
                hintText: hint,
                isDense: true,
                filled: true,
                fillColor: colors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSize.radius_full),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (text) => context.read<SplitFormBloc>().add(
                ChangeShareInput(personId: widget.person.id, text: text),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSize.padding_8),
    child: Text(
      text,
      style: AppFontStyles.appFont(
        fontSize: AppSize.fontSize_11,
        fontWeight: FontWeight.w500,
        color: context.colors.textMuted,
      ),
    ),
  );
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: AppFontStyles.appFont(
      fontSize: AppSize.fontSize_12,
      color: context.colors.textMuted,
    ),
  );
}

class _Choice extends StatelessWidget {
  const _Choice({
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
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected ? colors.ink : colors.surface,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSize.height_40),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSize.padding_14,
              ),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_13,
                    fontWeight: FontWeight.w500,
                    color: isSelected ? colors.textOnInk : colors.text,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
