import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_app_bar.dart';
import 'package:flutter_app/common_components/common_button.dart';
import 'package:flutter_app/common_components/common_card.dart';
import 'package:flutter_app/common_components/common_category_icon.dart';
import 'package:flutter_app/common_components/common_chip.dart';
import 'package:flutter_app/common_components/common_circular_progress_indicator.dart';
import 'package:flutter_app/common_components/common_confirmation_dialog.dart';
import 'package:flutter_app/common_components/common_empty_view.dart';
import 'package:flutter_app/common_components/common_snackbar.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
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
import 'package:flutter_app/features/split/presentation/pages/settle_up_sheet.dart';
import 'package:flutter_app/features/split/presentation/pages/split_form_sheet.dart';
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
  }

  @override
  Widget build(BuildContext context) => const _GroupDetailView();
}

class _GroupDetailView extends StatelessWidget {
  const _GroupDetailView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<GroupDetailBloc, GroupDetailState>(
      listenWhen: (previous, current) =>
          previous.status != current.status ||
          previous.paymentCount != current.paymentCount,
      listener: (context, state) {
        if (state.status == GroupDetailStatus.left) {
          context.pop();
        } else if (state.status == GroupDetailStatus.failure) {
          CommonSnackbar.show(
            context,
            message: state.failure?.message(l10n) ?? l10n.groupMissingError,
            isError: true,
          );
        } else if (state.paymentCount > 0) {
          CommonSnackbar.show(context, message: l10n.paymentRecorded);
        }
      },
      child: Scaffold(
        backgroundColor: context.colors.canvas,
        body: SafeArea(
          child: BlocBuilder<GroupDetailBloc, GroupDetailState>(
            builder: (context, state) {
              final group = state.group;
              if (group == null) {
                return Column(
                  children: [
                    CommonAppBar(title: l10n.splitTitle),
                    Expanded(
                      child: state.status == GroupDetailStatus.notFound
                          ? CommonEmptyView(
                              icon: LucideIcons.users,
                              title: l10n.groupNotFound,
                            )
                          : const Center(
                              child: CommonCircularProgressIndicator(),
                            ),
                    ),
                  ],
                );
              }
              return Column(
                children: [
                  CommonAppBar(
                    title: group.name,
                    trailing: _Menu(isAdmin: state.isAdmin),
                  ),
                  Expanded(child: _Content(state: state)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu({required this.isAdmin});

  final bool isAdmin;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<GroupDetailBloc>();
    return PopupMenuButton<String>(
      tooltip: l10n.groupMenu,
      icon: const Icon(LucideIcons.ellipsisVertical),
      onSelected: (value) async {
        final isLeave = value == 'leave';
        final confirmed = await CommonConfirmationDialog.show(
          context,
          title: isLeave ? l10n.leaveGroup : l10n.deleteGroup,
          message: isLeave ? l10n.leaveGroupBody : l10n.deleteGroupBody,
          confirmLabel: isLeave ? l10n.leaveGroup : l10n.deleteGroup,
        );
        if (confirmed) {
          bloc.add(isLeave ? const LeaveGroup() : const DeleteGroup());
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(value: 'leave', child: Text(l10n.leaveGroup)),
        if (isAdmin)
          PopupMenuItem(value: 'delete', child: Text(l10n.deleteGroup)),
      ],
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.state});

  final GroupDetailState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final group = state.group;
    final me = state.me;
    if (group == null || me == null) {
      return const SizedBox.shrink();
    }
    final members = [for (final member in group.members) member.person];
    return ListView(
      padding: const EdgeInsets.all(AppSize.padding_16),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.memberCount(group.members.length),
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_13,
                  color: context.colors.textMuted,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: () => _addMember(
                context,
                group.members.map((m) => m.userId).toSet(),
              ),
              icon: const Icon(LucideIcons.userPlus, size: AppSize.icon_16),
              label: Text(l10n.addMember),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: CommonButton(
                label: l10n.addExpenseButton,
                isUppercase: false,
                height: AppSize.height_44,
                onPressed: () =>
                    SplitFormSheet.show(context, fixedGroupId: group.id),
              ),
            ),
            const SizedBox(width: AppSize.space_8),
            Expanded(
              child: CommonButton(
                label: l10n.settleUp,
                variant: CommonButtonVariant.surface,
                isUppercase: false,
                height: AppSize.height_44,
                onPressed: () =>
                    SettleUpSheet.show(context, members: members, from: me),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSize.space_16),
        _BalancesCard(state: state, me: me, members: members),
        const SizedBox(height: AppSize.space_16),
        Text(
          l10n.groupExpensesTitle,
          style: AppFontStyles.appFont(
            fontSize: AppSize.fontSize_15,
            fontWeight: FontWeight.w500,
            color: context.colors.text,
          ),
        ),
        const SizedBox(height: AppSize.space_8),
        if (state.expenses.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppSize.padding_16),
            child: Text(
              l10n.noGroupExpenses,
              textAlign: TextAlign.center,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_13,
                color: context.colors.textMuted,
              ),
            ),
          )
        else
          CommonCard(
            isNested: true,
            padding: const EdgeInsets.all(AppSize.padding_8),
            child: Column(
              children: [
                for (final expense in state.expenses)
                  _ExpenseRow(
                    key: ValueKey(expense.id),
                    expense: expense,
                    me: me,
                  ),
              ],
            ),
          ),
        const SizedBox(height: AppSize.padding_32),
      ],
    );
  }

  Future<void> _addMember(BuildContext context, Set<String> existing) async {
    final bloc = context.read<GroupDetailBloc>();
    final l10n = context.l10n;
    final friends = await sl<WatchFriendsUseCase>()().first;
    final candidates = friends.where((f) => !existing.contains(f.id)).toList();
    if (!context.mounted) {
      return;
    }
    final picked = await showModalBottomSheet<FriendEntity>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: candidates.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(AppSize.padding_24),
                child: Text(l10n.addMemberNoFriends),
              )
            : ListView(
                shrinkWrap: true,
                children: [
                  for (final friend in candidates)
                    ListTile(
                      title: Text(friend.person.displayName),
                      subtitle: Text('@${friend.person.username}'),
                      onTap: () => Navigator.of(sheetContext).pop(friend),
                    ),
                ],
              ),
      ),
    );
    if (picked != null) {
      bloc.add(AddMember(picked.person));
    }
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
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.balancesTitle,
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_15,
                    fontWeight: FontWeight.w500,
                    color: colors.text,
                  ),
                ),
              ),
              Text(
                l10n.simplifyDebts,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_12,
                  color: colors.textMuted,
                ),
              ),
              IconButton(
                tooltip: l10n.simplifyDebts,
                icon: const Icon(LucideIcons.info, size: AppSize.icon_16),
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    content: Text(
                      group.simplifyDebts
                          ? l10n.simplifyInfoOn
                          : l10n.simplifyInfoOff,
                    ),
                  ),
                ),
              ),
              Switch(
                value: group.simplifyDebts,
                activeThumbColor: colors.mint,
                activeTrackColor: colors.ink,
                onChanged: state.status == GroupDetailStatus.working
                    ? null
                    : (_) => context.read<GroupDetailBloc>().add(
                        const ToggleSimplify(),
                      ),
              ),
            ],
          ),
          if (debts.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSize.padding_12),
              child: Text(
                l10n.allSettledUp,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_13,
                  color: colors.textMuted,
                ),
              ),
            )
          else
            for (final debt in debts)
              _DebtRow(debt: debt, me: me, members: members),
          const SizedBox(height: AppSize.space_8),
          Wrap(
            spacing: AppSize.space_8,
            runSpacing: AppSize.space_8,
            children: [
              for (final member in members)
                CommonChip(
                  label:
                      '${member.id == me.id ? l10n.youLabel : member.firstName} '
                      '${MoneyFormat.exact(balances.balanceOf(member.id))}',
                  variant: balances.balanceOf(member.id) > 0
                      ? CommonChipVariant.positive
                      : balances.balanceOf(member.id) < 0
                      ? CommonChipVariant.negative
                      : CommonChipVariant.neutral,
                ),
            ],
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
    final text = iOwe
        ? l10n.debtYouOwe(debt.to.firstName, amount)
        : owedToMe
        ? l10n.debtOwesYou(debt.from.firstName, amount)
        : l10n.debtOwes(debt.from.firstName, debt.to.firstName, amount);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSize.padding_8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_13,
                fontWeight: FontWeight.w500,
                color: iOwe ? colors.danger : colors.text,
              ),
            ),
          ),
          if (iOwe || owedToMe)
            TextButton(
              onPressed: () => SettleUpSheet.show(
                context,
                members: members,
                from: debt.from,
                to: debt.to,
                amountMinor: debt.amountMinor,
              ),
              child: Text(
                iOwe ? l10n.payAmount(amount) : l10n.recordPaymentReceived,
              ),
            ),
        ],
      ),
    );
  }
}

class _ExpenseRow extends StatelessWidget {
  const _ExpenseRow({super.key, required this.expense, required this.me});

  final ExpenseEntity expense;
  final PersonRef me;

  String _status(BuildContext context) {
    final l10n = context.l10n;
    final mine = expense.splitOf(me.id);
    final iPaid = expense.payer.id == me.id;
    if (expense.isSettlement) {
      return iPaid
          ? l10n.rowYouPaid(MoneyFormat.amount(expense.amountMinor))
          : mine != null
          ? l10n.rowYouReceived
          : l10n.rowPayment;
    }
    if (expense.splits.isEmpty) {
      return iPaid
          ? l10n.rowYouPaid(MoneyFormat.amount(expense.amountMinor))
          : l10n.rowNotInvolved;
    }
    if (iPaid) {
      final lent = expense.splits
          .where((s) => s.userId != me.id && !s.isPaid)
          .fold(0, (sum, s) => sum + s.amountMinor);
      return lent > 0
          ? l10n.rowYouLent(MoneyFormat.amount(lent))
          : l10n.rowAllSettled;
    }
    if (mine == null) {
      return l10n.rowNotInvolved;
    }
    return mine.isPaid
        ? l10n.rowSettled
        : l10n.rowYouOweAmount(MoneyFormat.amount(mine.amountMinor));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final visual = CategorySuggestion.visualFor(
      category: null,
      description: expense.description,
      isIncome: false,
      isSplit: true,
    );
    return InkWell(
      borderRadius: BorderRadius.circular(AppSize.radius_16),
      onTap: () => context.pushNamed(
        AppRouter.splitExpenseDetailName,
        pathParameters: {AppRouter.idParam: expense.id},
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSize.padding_10),
        child: Row(
          children: [
            CommonCategoryIcon(visual: visual),
            const SizedBox(width: AppSize.space_12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    expense.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFontStyles.appFont(
                      fontSize: AppSize.fontSize_14,
                      fontWeight: FontWeight.w500,
                      color: colors.text,
                    ),
                  ),
                  Text(
                    '${l10n.paidByName(expense.payer.id == me.id ? l10n.youLabel : expense.payer.firstName, MoneyFormat.amount(expense.amountMinor))}'
                    ' · ${AppDateFormat.dayMonth(expense.expenseDate)}',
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
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppSize.width_96),
              child: Text(
                _status(context),
                textAlign: TextAlign.end,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_12,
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
