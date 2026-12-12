import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_button.dart';
import 'package:flutter_app/common_components/common_card.dart';
import 'package:flutter_app/common_components/common_bottom_sheet.dart';
import 'package:flutter_app/common_components/common_circular_progress_indicator.dart';
import 'package:flutter_app/common_components/common_empty_view.dart';
import 'package:flutter_app/common_components/common_snackbar.dart';
import 'package:flutter_app/common_components/common_status_sheet.dart';
import 'package:flutter_app/common_components/common_transaction_card.dart';
import 'package:flutter_app/common_components/common_transaction_day_header.dart';
import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_durations.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/constants/app_assets.dart';
import 'package:flutter_app/common_components/common_illustration.dart';
import 'package:flutter_app/core/domain/category_suggestion.dart';
import 'package:flutter_app/core/domain/entities/expense_entity.dart';
import 'package:flutter_app/core/domain/entities/person_ref.dart';
import 'package:flutter_app/core/domain/group_balances.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/extensions/failure_message_extension.dart';
import 'package:flutter_app/core/routing/app_router.dart';
import 'package:flutter_app/core/utils/date_format.dart';
import 'package:flutter_app/core/utils/money_format.dart';
import 'package:flutter_app/features/friends/domain/entities/friend_entity.dart';
import 'package:flutter_app/features/friends/domain/usecases/watch_friends_use_case.dart';
import 'package:flutter_app/features/split/presentation/bloc/group_detail_bloc.dart';
import 'package:flutter_app/features/split/presentation/bloc/group_detail_event.dart';
import 'package:flutter_app/features/split/presentation/bloc/group_detail_state.dart';
import 'package:flutter_app/features/split/presentation/bloc/split_bloc.dart';
import 'package:flutter_app/features/split/presentation/bloc/split_event.dart';
import 'package:flutter_app/features/split/presentation/pages/settle_up_sheet.dart';
import 'package:flutter_app/features/split/presentation/pages/split_form_sheet.dart';
import 'package:flutter_app/features/split/presentation/widgets/friend_pick_row.dart';
import 'package:flutter_app/features/split/presentation/widgets/group_action_status.dart';
import 'package:flutter_app/features/split/presentation/widgets/group_cover.dart';
import 'package:flutter_app/features/split/presentation/widgets/split_summary_header.dart';
import 'package:flutter_app/injection_container.dart';

/// `/split/group/:id`.
class GroupDetailPage extends StatefulWidget {
  const GroupDetailPage({super.key, required this.groupId, required this.me});

  final String groupId;
  final PersonRef me;

  @override
  State<GroupDetailPage> createState() => _GroupDetailPageState();
}

class _GroupDetailPageState extends State<GroupDetailPage> {
  @override
  void initState() {
    super.initState();
    context.read<GroupDetailBloc>().add(
      WatchGroup(groupId: widget.groupId, me: widget.me),
    );
    context.read<SplitBloc>().add(WatchSplit(widget.me.id));
  }

  @override
  Widget build(BuildContext context) => const _GroupDetailView();
}

class _GroupDetailView extends StatelessWidget {
  const _GroupDetailView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MultiBlocListener(
      listeners: [
        BlocListener<GroupDetailBloc, GroupDetailState>(
          listenWhen: (previous, current) => previous.status != current.status,
          listener: (context, state) {
            if (state.status == GroupDetailStatus.left) {
              context.pop();
            } else if (state.status == GroupDetailStatus.failure) {
              CommonSnackbar.show(
                context,
                message: state.failure?.message(l10n) ?? l10n.groupMissingError,
                isError: true,
              );
            }
          },
        ),
        BlocListener<GroupDetailBloc, GroupDetailState>(
          listenWhen: (previous, current) =>
              previous.toggleFailureCount != current.toggleFailureCount,
          listener: (context, state) => CommonStatusSheet.showError(
            context,
            title: l10n.simplifyErrorTitle,
            message: l10n.simplifyErrorMessage,
          ),
        ),
      ],
      child: Scaffold(
        backgroundColor: context.colors.canvas,
        body: SafeArea(
          child: BlocBuilder<GroupDetailBloc, GroupDetailState>(
            builder: (context, state) {
              if (state.group == null) {
                return state.status == GroupDetailStatus.notFound
                    ? CommonEmptyView(
                        icon: LucideIcons.users,
                        title: l10n.groupNotFound,
                      )
                    : const Center(child: CommonCircularProgressIndicator());
              }
              return _Content(state: state);
            },
          ),
        ),
      ),
    );
  }
}

/// `GroupDetailView.tsx`, top to bottom.
class _Content extends StatelessWidget {
  const _Content({required this.state});

  final GroupDetailState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final group = state.group;
    final me = state.me;
    if (group == null || me == null) {
      return const SizedBox.shrink();
    }
    final members = [for (final member in group.members) member.person];
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSize.padding_16,
        AppSize.padding_16,
        AppSize.padding_16,
        AppSize.padding_128,
      ),
      children: [
        const SplitTitleRow(showSplitButton: false),
        const SizedBox(height: AppSize.space_16),
        _HeaderCard(
          name: group.name,
          memberCount: group.members.length,
          canDelete: state.isAdmin,
          existingIds: {for (final member in group.members) member.userId},
        ),
        const SizedBox(height: AppSize.space_16),
        Row(
          children: [
            Expanded(
              child: CommonButton(
                label: l10n.addExpenseButton,
                leadingIcon: LucideIcons.plus,
                isUppercase: false,
                labelFontSize: AppSize.fontSize_14,
                onPressed: () =>
                    SplitFormSheet.show(context, fixedGroupId: group.id),
              ),
            ),
            const SizedBox(width: AppSize.space_12),
            Expanded(
              child: CommonButton(
                label: l10n.settleUp,
                leadingIcon: LucideIcons.handshake,
                variant: CommonButtonVariant.outline,
                isUppercase: false,
                labelFontSize: AppSize.fontSize_14,
                onPressed: () =>
                    SettleUpSheet.show(context, members: members, from: me),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSize.space_16),
        _BalancesCard(state: state, me: me, members: members),
        const SizedBox(height: AppSize.space_16),
        // Same layout as the home list: title on the page, rows in one
        // nested white card split by thin dividers.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSize.padding_4),
          child: _CardTitle(
            text: l10n.groupExpensesCount(state.expenses.length),
          ),
        ),
        if (state.expenses.isEmpty)
          Container(
            padding: const EdgeInsets.all(AppSize.padding_24),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(AppSize.radius_24),
            ),
            child: Column(
              children: [
                const SizedBox(
                  height: AppSize.height_140,
                  child: CommonIllustration(
                    asset: AppAssets.emptyGroupExpenses,
                    fallbackSize: AppSize.height_56,
                  ),
                ),
                const SizedBox(height: AppSize.space_12),
                Text(
                  l10n.noGroupExpenses,
                  textAlign: TextAlign.center,
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_13,
                    color: colors.textMuted,
                  ),
                ),
              ],
            ),
          )
        else
          for (final day in _byDay(state.expenses)) ...[
            CommonTransactionDayHeader(
              date: day.first.expenseDate,
              showMonth: day.first.expenseDate.yearMonth != YearMonth.current(),
            ),
            const SizedBox(height: AppSize.space_8),
            CommonCard(
              isNested: true,
              padding: const EdgeInsets.all(AppSize.padding_8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, expense) in day.indexed) ...[
                    if (index > 0)
                      Divider(
                        height: AppSize.height_1,
                        thickness: AppSize.border_1,
                        color: colors.surface,
                      ),
                    _ExpenseItem(
                      key: ValueKey(expense.id),
                      expense: expense,
                      me: me,
                      groupName: group.name,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSize.space_16),
          ],
      ],
    );
  }
}

/// Group expenses split into days, newest day first, like the home list.
List<List<ExpenseEntity>> _byDay(List<ExpenseEntity> expenses) {
  final sorted = [...expenses]
    ..sort((a, b) => b.expenseDate.compareTo(a.expenseDate));
  final days = <List<ExpenseEntity>>[];
  for (final expense in sorted) {
    if (days.isNotEmpty && days.last.first.expenseDate == expense.expenseDate) {
      days.last.add(expense);
    } else {
      days.add([expense]);
    }
  }
  return days;
}

class _CardTitle extends StatelessWidget {
  const _CardTitle({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSize.padding_12),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppFontStyles.appFont(
          fontSize: AppSize.fontSize_14,
          fontWeight: FontWeight.w500,
          color: colors.text,
        ),
      ),
    );
  }
}

/// Back button, name and member count, Add Member, and delete (or leave)
/// with an inline Confirm / Cancel.
class _HeaderCard extends StatefulWidget {
  const _HeaderCard({
    required this.name,
    required this.memberCount,
    required this.canDelete,
    required this.existingIds,
  });

  final String name;
  final int memberCount;
  final bool canDelete;
  final Set<String> existingIds;

  @override
  State<_HeaderCard> createState() => _HeaderCardState();
}

class _HeaderCardState extends State<_HeaderCard> {
  bool _confirming = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final bloc = context.read<GroupDetailBloc>();
    return CommonCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GroupCover(name: widget.name, height: AppSize.height_140),
          Padding(
            padding: const EdgeInsets.all(AppSize.padding_16),
            child: Row(
              children: [
                _RoundIconButton(
                  icon: LucideIcons.arrowLeft,
                  tooltip: l10n.back,
                  onTap: () => context.pop(),
                ),
                const SizedBox(width: AppSize.space_12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_17,
                          fontWeight: FontWeight.w500,
                          color: colors.text,
                        ),
                      ),
                      Text(
                        l10n.groupMembersTotal(widget.memberCount),
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_12,
                          color: colors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSize.space_8),
                if (_confirming) ...[
                  _SmallPill(
                    label: l10n.confirmLabel,
                    background: colors.danger,
                    foreground: colors.textOnInk,
                    onTap: () => bloc.add(
                      widget.canDelete
                          ? const DeleteGroup()
                          : const LeaveGroup(),
                    ),
                  ),
                  const SizedBox(width: AppSize.space_8),
                  _SmallPill(
                    label: l10n.cancel,
                    background: colors.surface,
                    foreground: colors.text,
                    onTap: () => setState(() => _confirming = false),
                  ),
                ] else
                  // Add member and the destructive action share one menu, so
                  // delete is never a single tap away from the back button.
                  PopupMenuButton<_HeaderAction>(
                    tooltip: l10n.groupOptions,
                    color: colors.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSize.radius_12),
                    ),
                    icon: Icon(
                      LucideIcons.ellipsisVertical,
                      size: AppSize.icon_18,
                      color: colors.text,
                    ),
                    onSelected: (action) => switch (action) {
                      _HeaderAction.addMember => _AddMembersSheet.show(
                        context,
                        widget.existingIds,
                      ),
                      _HeaderAction.remove => setState(
                        () => _confirming = true,
                      ),
                    },
                    itemBuilder: (_) => [
                      _menuItem(
                        _HeaderAction.addMember,
                        LucideIcons.userPlus,
                        l10n.addMember,
                        colors.text,
                      ),
                      _menuItem(
                        _HeaderAction.remove,
                        widget.canDelete
                            ? LucideIcons.trash2
                            : LucideIcons.logOut,
                        widget.canDelete ? l10n.deleteGroup : l10n.leaveGroup,
                        colors.danger,
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum _HeaderAction { addMember, remove }

PopupMenuItem<_HeaderAction> _menuItem(
  _HeaderAction value,
  IconData icon,
  String label,
  Color color,
) => PopupMenuItem(
  value: value,
  child: Row(
    children: [
      Icon(icon, size: AppSize.icon_16, color: color),
      const SizedBox(width: AppSize.space_12),
      Text(
        label,
        style: AppFontStyles.appFont(
          fontSize: AppSize.fontSize_14,
          color: color,
        ),
      ),
    ],
  ),
);

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      label: tooltip,
      child: Material(
        color: colors.surface,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: AppSize.width_36,
            height: AppSize.height_36,
            child: Icon(icon, size: AppSize.icon_16, color: colors.text),
          ),
        ),
      ),
    );
  }
}

class _SmallPill extends StatelessWidget {
  const _SmallPill({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.height_32),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSize.padding_12),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_12,
                  fontWeight: FontWeight.w500,
                  color: foreground,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BalancesCard extends StatelessWidget {
  const _BalancesCard({
    required this.state,
    required this.me,
    required this.members,
  });

  final GroupDetailState state;
  final PersonRef me;
  final List<PersonRef> members;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final group = state.group;
    final balances = state.balances;
    if (group == null || balances == null) {
      return const SizedBox.shrink();
    }
    final debts = state.debts;
    return CommonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardTitle(text: l10n.balancesAndSettlement),
          _SimplifyRow(
            isOn: group.simplifyDebts,
            isBusy: state.status == GroupDetailStatus.working,
          ),
          const SizedBox(height: AppSize.space_12),
          if (debts.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSize.padding_4),
              child: Row(
                children: [
                  Icon(
                    LucideIcons.circleCheck,
                    size: AppSize.icon_16,
                    color: colors.mintDeep,
                  ),
                  const SizedBox(width: AppSize.space_8),
                  Expanded(
                    child: Text(
                      l10n.allSettledUp,
                      style: AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_13,
                        color: colors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            for (final debt in debts)
              _DebtRow(debt: debt, me: me, members: members),
          Padding(
            padding: const EdgeInsets.only(top: AppSize.padding_16),
            child: Divider(
              height: AppSize.height_1,
              thickness: AppSize.border_1,
              color: colors.surface,
            ),
          ),
          const SizedBox(height: AppSize.space_8),
          for (final member in members)
            _BalanceRow(
              name: member.id == me.id ? l10n.youLabel : member.displayName,
              amountMinor: balances.balanceOf(member.id),
            ),
        ],
      ),
    );
  }
}

/// One ledger line per member: name left, signed figure right. Only the
/// figure carries color.
class _BalanceRow extends StatelessWidget {
  const _BalanceRow({required this.name, required this.amountMinor});

  final String name;
  final int amountMinor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = amountMinor > 0
        ? colors.mintDeep
        : amountMinor < 0
        ? colors.danger
        : colors.textMuted;
    final amount = amountMinor > 0
        ? '+${MoneyFormat.exact(amountMinor)}'
        : amountMinor < 0
        ? '-${MoneyFormat.exact(-amountMinor)}'
        : MoneyFormat.rounded(0);
    return SizedBox(
      height: AppSize.height_36,
      child: Row(
        children: [
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_13,
                color: colors.text,
              ),
            ),
          ),
          Text(
            amount,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_13,
              fontWeight: FontWeight.w500,
              color: color,
            ).copyWith(fontFeatures: _tabular),
          ),
        ],
      ),
    );
  }
}

/// "Simplify debts" with an info popup and a mint switch.
class _SimplifyRow extends StatelessWidget {
  const _SimplifyRow({required this.isOn, required this.isBusy});

  final bool isOn;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSize.padding_12,
        vertical: AppSize.padding_8,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSize.radius_16),
      ),
      child: Row(
        children: [
          Text(
            l10n.simplifyDebts,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_13,
              fontWeight: FontWeight.w500,
              color: colors.text,
            ),
          ),
          IconButton(
            tooltip: l10n.simplifyHowTitle,
            icon: Icon(
              LucideIcons.info,
              size: AppSize.icon_16,
              color: colors.textMuted,
            ),
            onPressed: () => showDialog<void>(
              context: context,
              builder: (dialogContext) => _SimplifyInfo(isOn: isOn),
            ),
          ),
          const Spacer(),
          Semantics(
            toggled: isOn,
            label: l10n.simplifyDebts,
            child: GestureDetector(
              onTap: isBusy
                  ? null
                  : () => context.read<GroupDetailBloc>().add(
                      const ToggleSimplify(),
                    ),
              child: Opacity(
                opacity: isBusy ? AppSize.opacity_50 : 1,
                child: AnimatedContainer(
                  duration: AppDurations.medium,
                  width: AppSize.width_44,
                  height: AppSize.height_24,
                  padding: const EdgeInsets.all(AppSize.padding_2),
                  alignment: isOn
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  decoration: BoxDecoration(
                    color: isOn ? colors.mintDeep : colors.textMuted,
                    borderRadius: BorderRadius.circular(AppSize.radius_full),
                  ),
                  child: Container(
                    width: AppSize.width_20,
                    height: AppSize.height_20,
                    decoration: const BoxDecoration(
                      color: AppColors.white100,
                      shape: BoxShape.circle,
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

class _SimplifyInfo extends StatelessWidget {
  const _SimplifyInfo({required this.isOn});

  final bool isOn;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    TextSpan line(String label, String text) => TextSpan(
      children: [
        TextSpan(
          text: '$label ',
          style: AppFontStyles.appFont(
            fontSize: AppSize.fontSize_12,
            fontWeight: FontWeight.w500,
            color: colors.text,
          ),
        ),
        TextSpan(
          text: text,
          style: AppFontStyles.appFont(
            fontSize: AppSize.fontSize_12,
            color: colors.textMuted,
          ),
        ),
      ],
    );
    return AlertDialog(
      backgroundColor: colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSize.radius_20),
      ),
      title: Text(
        l10n.simplifyHowTitle,
        style: AppFontStyles.appFont(
          fontSize: AppSize.fontSize_13,
          fontWeight: FontWeight.w500,
          color: colors.text,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(line(l10n.simplifyOnLabel, l10n.simplifyInfoOn)),
          const SizedBox(height: AppSize.space_8),
          Text.rich(line(l10n.simplifyOffLabel, l10n.simplifyInfoOff)),
          const SizedBox(height: AppSize.space_8),
          Text(
            l10n.simplifyCurrently(isOn ? l10n.stateOn : l10n.stateOff),
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_12,
              color: colors.text,
            ),
          ),
        ],
      ),
    );
  }
}

class _DebtRow extends StatelessWidget {
  const _DebtRow({required this.debt, required this.me, required this.members});

  final Debt debt;
  final PersonRef me;
  final List<PersonRef> members;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final amount = MoneyFormat.exact(debt.amountMinor);
    final iOwe = debt.from.id == me.id;
    final owedToMe = debt.to.id == me.id;
    final title = iOwe
        ? l10n.debtsYouOweLine(debt.to.displayName)
        : owedToMe
        ? l10n.debtsOwesYouLine(debt.from.displayName)
        : l10n.debtsOwesLine(debt.from.displayName, debt.to.displayName);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSize.padding_8),
      child: Container(
        padding: const EdgeInsets.all(AppSize.padding_12),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppSize.radius_16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_13,
                          fontWeight: FontWeight.w500,
                          color: colors.text,
                        ),
                      ),
                      const SizedBox(height: AppSize.space_2),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              debt.from.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppFontStyles.appFont(
                                fontSize: AppSize.fontSize_11,
                                color: colors.textMuted,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSize.padding_4,
                            ),
                            child: Icon(
                              LucideIcons.arrowRight,
                              size: AppSize.icon_12,
                              color: colors.textMuted,
                            ),
                          ),
                          Flexible(
                            child: Text(
                              debt.to.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppFontStyles.appFont(
                                fontSize: AppSize.fontSize_11,
                                color: colors.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSize.space_12),
                Text(
                  amount,
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_15,
                    fontWeight: FontWeight.w500,
                    color: iOwe
                        ? colors.danger
                        : owedToMe
                        ? colors.mintDeep
                        : colors.text,
                  ).copyWith(fontFeatures: _tabular),
                ),
              ],
            ),
            if (iOwe || owedToMe) ...[
              const SizedBox(height: AppSize.space_12),
              CommonButton(
                label: iOwe
                    ? l10n.payAmount(amount)
                    : l10n.recordPaymentReceived,
                variant: CommonButtonVariant.outline,
                isUppercase: false,
                height: AppSize.height_32,
                labelFontSize: AppSize.fontSize_13,
                onPressed: () => SettleUpSheet.show(
                  context,
                  members: members,
                  from: debt.from,
                  to: debt.to,
                  amountMinor: debt.amountMinor,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One group expense (`GroupExpenseItem`): tap swaps the right-hand
/// summary for delete / details buttons.
class _ExpenseItem extends StatefulWidget {
  const _ExpenseItem({
    super.key,
    required this.expense,
    required this.me,
    required this.groupName,
  });

  final ExpenseEntity expense;
  final PersonRef me;
  final String groupName;

  @override
  State<_ExpenseItem> createState() => _ExpenseItemState();
}

class _ExpenseItemState extends State<_ExpenseItem> {
  /// Caption, amount and tone of the right-hand summary.
  (String, String?, Color) _summary(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final expense = widget.expense;
    final me = widget.me;
    final mine = expense.splitOf(me.id);
    final iPaid = expense.payer.id == me.id;
    final total = MoneyFormat.amount(expense.amountMinor);
    if (expense.splits.isEmpty) {
      return iPaid
          ? (l10n.captionYouPaid, total, colors.text)
          : (l10n.captionNotSplit, null, colors.textMuted);
    }
    if (expense.isSettlement) {
      return iPaid
          ? (l10n.captionYouPaid, total, colors.text)
          : mine != null
          ? (l10n.captionYouReceived, total, colors.mintDeep)
          : (l10n.captionPayment, total, colors.textMuted);
    }
    if (iPaid) {
      final lent = expense.splits
          .where((s) => s.userId != me.id && !s.isPaid)
          .fold(0, (sum, s) => sum + s.amountMinor);
      return lent > 0
          ? (l10n.captionYouLent, MoneyFormat.amount(lent), colors.mintDeep)
          : (l10n.captionAllSettled, null, colors.mintDeep);
    }
    if (mine == null) {
      return (l10n.captionNotInvolved, null, colors.textMuted);
    }
    return mine.isPaid
        ? (
            l10n.captionSettled,
            MoneyFormat.amount(mine.amountMinor),
            colors.mintDeep,
          )
        : (
            l10n.captionYouOwe,
            MoneyFormat.amount(mine.amountMinor),
            colors.danger,
          );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final bloc = context.read<GroupDetailBloc>();
    final payerName = widget.expense.payer.id == widget.me.id
        ? context.l10n.youLabel
        : widget.expense.payer.displayName;
    final confirmed = await CommonBottomSheet.show<bool>(
      context,
      builder: (_) => _DeleteExpenseSheet(
        expense: widget.expense,
        payerName: payerName,
        groupName: widget.groupName,
      ),
    );
    if (!(confirmed ?? false) || !context.mounted) {
      return;
    }
    final l10n = context.l10n;
    await runGroupAction(
      context,
      bloc: bloc,
      event: DeleteGroupExpense(widget.expense.id),
      processingTitle: l10n.expenseDeletingTitle,
      processingMessage: l10n.expenseDeletingMessage,
      successTitle: l10n.expenseDeletedTitle,
      successMessage: l10n.expenseDeletedMessage,
      buttonText: l10n.statusDone,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final expense = widget.expense;
    final visual = CategorySuggestion.visualFor(
      category: null,
      description: expense.description,
      isIncome: false,
      isSplit: true,
    );
    final (caption, amount, tone) = _summary(context);
    final payerName = expense.payer.id == widget.me.id
        ? l10n.youLabel
        : expense.payer.displayName;
    return CommonTransactionCard(
      visual: visual,
      title: expense.description,
      subtitle:
          '$payerName ${l10n.paidAmountSuffix(MoneyFormat.amount(expense.amountMinor))}',
      amount: amount,
      amountColor: tone,
      note: caption,
      noteColor: amount == null ? colors.textMuted : tone,
      noteBold: amount != null,
      chips: [
        if (expense.isSettlement)
          CommonTransactionChip(
            label: l10n.settlementBadge,
            icon: LucideIcons.handshake,
            foreground: colors.fg,
            background: colors.mint,
          )
        else
          CommonTransactionChip(
            label: l10n.chipSplit,
            icon: LucideIcons.users,
            foreground: colors.lavenderDeep,
          ),
      ],
      actionsBuilder: (close) => [
        CommonTransactionAction(
          icon: LucideIcons.trash2,
          color: colors.danger,
          background: colors.card,
          borderColor: colors.danger.withValues(alpha: AppSize.opacity_30),
          tooltip: l10n.deleteExpenseAction,
          onTap: () {
            close();
            _confirmDelete(context);
          },
        ),
        CommonTransactionAction(
          icon: LucideIcons.info,
          color: colors.textMuted,
          background: colors.surface,
          borderColor: colors.surface,
          tooltip: l10n.viewDetailsAction,
          onTap: () => context.pushNamed(
            AppRouter.splitExpenseDetailName,
            pathParameters: {AppRouter.idParam: expense.id},
          ),
        ),
      ],
    );
  }
}

class _DeleteExpenseSheet extends StatelessWidget {
  const _DeleteExpenseSheet({
    required this.expense,
    required this.payerName,
    required this.groupName,
  });

  final ExpenseEntity expense;
  final String payerName;
  final String groupName;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return CommonSheetLayout(
      title: l10n.deleteExpenseTitle,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CommonButton(
            label: l10n.deleteExpenseConfirm,
            variant: CommonButtonVariant.danger,
            isUppercase: false,
            labelFontSize: AppSize.fontSize_14,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: AppSize.space_8),
          CommonButton(
            label: l10n.cancel,
            variant: CommonButtonVariant.surface,
            isUppercase: false,
            labelFontSize: AppSize.fontSize_14,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSize.padding_16),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(AppSize.radius_20),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.expenseToDelete.toUpperCase(),
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_11,
                          fontWeight: FontWeight.w500,
                          color: colors.textMuted,
                        ),
                      ),
                      Text(
                        expense.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_16,
                          fontWeight: FontWeight.w500,
                          color: colors.text,
                        ),
                      ),
                      Text(
                        '${l10n.paidByTitle} $payerName · ${AppDateFormat.display(expense.expenseDate)}',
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
                const SizedBox(width: AppSize.space_12),
                Text(
                  MoneyFormat.amount(expense.amountMinor),
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_18,
                    fontWeight: FontWeight.w600,
                    color: colors.text,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSize.space_16),
          Container(
            padding: const EdgeInsets.all(AppSize.padding_14),
            decoration: BoxDecoration(
              color: colors.dangerSoft,
              borderRadius: BorderRadius.circular(AppSize.radius_16),
            ),
            child: Text(
              l10n.deleteExpenseWarning(groupName),
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_13,
                color: colors.danger,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// `AddMemberToGroupModal.tsx`: pick several friends, add them together.
abstract final class _AddMembersSheet {
  static Future<void> show(BuildContext context, Set<String> existing) async {
    final bloc = context.read<GroupDetailBloc>();
    final people = await CommonBottomSheet.show<List<PersonRef>>(
      context,
      builder: (_) => _AddMembersView(existing: existing),
    );
    final groupName = bloc.state.group?.name ?? '';
    if (people == null || people.isEmpty || !context.mounted) {
      return;
    }
    final l10n = context.l10n;
    await runGroupAction(
      context,
      bloc: bloc,
      event: AddMembers(people),
      processingTitle: l10n.membersAddingTitle,
      processingMessage: l10n.membersAddingMessage(groupName),
      successMessage: l10n.membersAddedMessage(groupName),
      buttonText: l10n.statusDone,
    );
  }
}

class _AddMembersView extends StatefulWidget {
  const _AddMembersView({required this.existing});

  final Set<String> existing;

  @override
  State<_AddMembersView> createState() => _AddMembersViewState();
}

class _AddMembersViewState extends State<_AddMembersView> {
  final Set<String> _selected = {};

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return StreamBuilder<List<FriendEntity>>(
      stream: sl<WatchFriendsUseCase>()(),
      builder: (context, snapshot) {
        final candidates = [
          for (final friend in snapshot.data ?? const <FriendEntity>[])
            if (!widget.existing.contains(friend.id)) friend,
        ];
        return CommonSheetLayout(
          title: l10n.addMembersTitle,
          footer: Row(
            children: [
              Expanded(
                child: CommonButton(
                  label: l10n.cancel,
                  variant: CommonButtonVariant.surface,
                  isUppercase: false,
                  labelFontSize: AppSize.fontSize_14,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(width: AppSize.space_12),
              Expanded(
                child: CommonButton(
                  label: l10n.addMembersButton,
                  isUppercase: false,
                  labelFontSize: AppSize.fontSize_14,
                  onPressed: _selected.isEmpty
                      ? null
                      : () => Navigator.of(context).pop([
                          for (final friend in candidates)
                            if (_selected.contains(friend.id)) friend.person,
                        ]),
                ),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: AppSize.padding_6),
                child: Text(
                  l10n.addMembersSelect,
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_12,
                    fontWeight: FontWeight.w500,
                    color: colors.textMuted,
                  ),
                ),
              ),
              if (candidates.isEmpty)
                Container(
                  padding: const EdgeInsets.all(AppSize.padding_12),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(AppSize.radius_16),
                  ),
                  child: Text(
                    l10n.addMembersNone,
                    textAlign: TextAlign.center,
                    style: AppFontStyles.appFont(
                      fontSize: AppSize.fontSize_12,
                      color: colors.textMuted,
                    ),
                  ),
                )
              else
                for (final friend in candidates)
                  FriendPickRow(
                    key: ValueKey(friend.id),
                    person: friend.person,
                    isSelected: _selected.contains(friend.id),
                    onTap: () => setState(() {
                      if (!_selected.remove(friend.id)) {
                        _selected.add(friend.id);
                      }
                    }),
                  ),
            ],
          ),
        );
      },
    );
  }
}

const _tabular = [FontFeature.tabularFigures()];
