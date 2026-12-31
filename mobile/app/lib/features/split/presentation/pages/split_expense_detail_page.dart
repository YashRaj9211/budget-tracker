import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_app_bar.dart';
import 'package:flutter_app/common_components/common_avatar.dart';
import 'package:flutter_app/common_components/common_button.dart';
import 'package:flutter_app/common_components/common_card.dart';
import 'package:flutter_app/common_components/common_checkbox_tile.dart';
import 'package:flutter_app/common_components/common_chip.dart';
import 'package:flutter_app/common_components/common_circular_progress_indicator.dart';
import 'package:flutter_app/common_components/common_confirmation_dialog.dart';
import 'package:flutter_app/common_components/common_empty_view.dart';
import 'package:flutter_app/common_components/common_snackbar.dart';
import 'package:flutter_app/common_components/common_status_sheet.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/domain/entities/expense_entity.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/extensions/failure_message_extension.dart';
import 'package:flutter_app/core/utils/date_format.dart';
import 'package:flutter_app/core/utils/money_format.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_app/features/transactions/presentation/bloc/transaction_details_bloc.dart';
import 'package:flutter_app/features/transactions/presentation/bloc/transaction_details_event.dart';
import 'package:flutter_app/features/transactions/presentation/bloc/transaction_details_state.dart';
import 'package:flutter_app/features/transactions/presentation/pages/transaction_form_sheet.dart';

/// `/split/expense/:id` (`pages/SplitExpenseDetail.tsx`).
class SplitExpenseDetailPage extends StatefulWidget {
  const SplitExpenseDetailPage({super.key, required this.expenseId});

  final String expenseId;

  @override
  State<SplitExpenseDetailPage> createState() => _SplitExpenseDetailPageState();
}

class _SplitExpenseDetailPageState extends State<SplitExpenseDetailPage> {
  @override
  void initState() {
    super.initState();
    context.read<TransactionDetailsBloc>().add(
      WatchTransaction(widget.expenseId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final myId = context.read<AuthBloc>().state.user?.id ?? '';
    return BlocListener<TransactionDetailsBloc, TransactionDetailsState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == TransactionDetailsStatus.deleted) {
          CommonSnackbar.show(context, message: l10n.transactionDeleted);
          context.pop();
        } else if (state.status == TransactionDetailsStatus.failure) {
          CommonSnackbar.show(
            context,
            message: state.failure?.message(l10n) ?? l10n.errorUnexpected,
            isError: true,
          );
        }
      },
      child: Scaffold(
        backgroundColor: context.colors.canvas,
        body: SafeArea(
          child: Column(
            children: [
              CommonAppBar(title: l10n.splitDetailTitle),
              Expanded(child: _Body(myId: myId)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.myId});

  final String myId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<TransactionDetailsBloc, TransactionDetailsState>(
      builder: (context, state) {
        final expense = state.expense;
        if (state.status == TransactionDetailsStatus.notFound) {
          return CommonEmptyView(
            icon: LucideIcons.receiptText,
            title: l10n.expenseNotFound,
          );
        }
        if (expense == null) {
          return const Center(child: CommonCircularProgressIndicator());
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSize.padding_16,
            AppSize.padding_16,
            AppSize.padding_16,
            AppSize.padding_128,
          ),
          children: [
            _Header(expense: expense, myId: myId),
            const SizedBox(height: AppSize.space_16),
            if (!expense.isSettlement)
              if (expense.splitOf(myId) case final mine?) ...[
                CommonCheckboxTile(
                  label: l10n.countShareInBudget(
                    MoneyFormat.amount(mine.amountMinor),
                  ),
                  description: l10n.countShareHint,
                  background: context.colors.card,
                  isOn: mine.includeInBudget,
                  onTap: () => context.read<TransactionDetailsBloc>().add(
                    ChangeShareInBudget(
                      userId: myId,
                      includeInBudget: !mine.includeInBudget,
                    ),
                  ),
                ),
                const SizedBox(height: AppSize.space_16),
              ],
            _PayerCard(expense: expense, myId: myId),
            const SizedBox(height: AppSize.space_16),
            _Shares(expense: expense, myId: myId),
            const SizedBox(height: AppSize.space_24),
            Row(
              children: [
                if (!expense.isSettlement) ...[
                  Expanded(
                    child: CommonButton(
                      label: l10n.edit,
                      variant: CommonButtonVariant.surface,
                      leadingIcon: LucideIcons.pencil,
                      isUppercase: false,
                      height: AppSize.height_44,
                      labelFontSize: AppSize.fontSize_14,
                      onPressed: () =>
                          TransactionFormSheet.show(context, editing: expense),
                    ),
                  ),
                  const SizedBox(width: AppSize.space_12),
                ],
                Expanded(
                  child: CommonButton(
                    label: l10n.delete,
                    variant: CommonButtonVariant.dangerSoft,
                    leadingIcon: LucideIcons.trash2,
                    isUppercase: false,
                    height: AppSize.height_44,
                    labelFontSize: AppSize.fontSize_14,
                    isLoading:
                        state.status == TransactionDetailsStatus.deleting,
                    onPressed: () async {
                      final bloc = context.read<TransactionDetailsBloc>();
                      final confirmed = await CommonConfirmationDialog.show(
                        context,
                        title: l10n.deleteTransactionTitle,
                        message: l10n.deleteSplitBody,
                        confirmLabel: l10n.delete,
                      );
                      if (confirmed) {
                        bloc.add(const DeleteTransaction());
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.expense, required this.myId});

  final ExpenseEntity expense;
  final String myId;

  String _summary(BuildContext context) {
    final l10n = context.l10n;
    final mine = expense.splitOf(myId);
    final iPaid = expense.payer.id == myId;
    if (expense.splits.isEmpty) {
      return iPaid ? l10n.summaryNotSplit : l10n.summaryNotInvolved;
    }
    if (iPaid) {
      final lent = expense.splits
          .where((s) => s.userId != myId && !s.isPaid)
          .fold(0, (sum, s) => sum + s.amountMinor);
      return lent > 0
          ? l10n.summaryYouLent(MoneyFormat.amount(lent))
          : l10n.summaryEveryoneSettled;
    }
    if (mine == null) {
      return l10n.summaryNotInvolved;
    }
    return mine.isPaid
        ? l10n.summaryYourShareSettled
        : l10n.summaryYouOwe(MoneyFormat.amount(mine.amountMinor));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return CommonCard(
      child: Column(
        children: [
          Text(
            expense.description,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_17,
              fontWeight: FontWeight.w500,
              color: colors.text,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              MoneyFormat.amount(expense.amountMinor),
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_32,
                fontWeight: FontWeight.w500,
                color: colors.text,
              ),
            ),
          ),
          Text(
            AppDateFormat.long(expense.expenseDate),
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_12,
              color: colors.textMuted,
            ),
          ),
          const SizedBox(height: AppSize.space_12),
          CommonChip(label: _summary(context), variant: CommonChipVariant.info),
        ],
      ),
    );
  }
}

class _PayerCard extends StatelessWidget {
  const _PayerCard({required this.expense, required this.myId});

  final ExpenseEntity expense;
  final String myId;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final payer = expense.payer;
    return CommonCard(
      isNested: true,
      child: Row(
        children: [
          CommonAvatar(
            initials: payer.initials,
            background: colors.lavender,
            foreground: colors.ink,
          ),
          const SizedBox(width: AppSize.space_12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense.isSettlement ? l10n.paidToTitle : l10n.paidByTitle,
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_12,
                    color: colors.textMuted,
                  ),
                ),
                Text(
                  payer.id == myId ? l10n.youLabel : payer.displayName,
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_14,
                    fontWeight: FontWeight.w500,
                    color: colors.text,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Shares extends StatelessWidget {
  const _Shares({required this.expense, required this.myId});

  final ExpenseEntity expense;
  final String myId;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final iPaid = expense.payer.id == myId;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.splitBetween(expense.splits.length),
          style: AppFontStyles.appFont(
            fontSize: AppSize.fontSize_15,
            fontWeight: FontWeight.w500,
            color: colors.text,
          ),
        ),
        const SizedBox(height: AppSize.space_8),
        CommonCard(
          isNested: true,
          child: Column(
            children: [
              for (final (index, share) in expense.splits.indexed) ...[
                if (index > 0)
                  Divider(
                    height: AppSize.height_1,
                    thickness: AppSize.border_1,
                    color: colors.surface,
                  ),
                _ShareRow(
                  key: ValueKey(share.id),
                  expense: expense,
                  share: share,
                  isMe: share.userId == myId,
                  iPaid: iPaid,
                  canSettle:
                      !expense.isSettlement &&
                      !share.isPaid &&
                      share.userId != expense.payer.id &&
                      (iPaid || share.userId == myId),
                  isFirst: index == 0,
                  isLast: index == expense.splits.length - 1,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// One person's share (`SplitExpenseDetail.tsx`): the settle button sits
/// under the row and turns into Cancel / Confirm when tapped.
class _ShareRow extends StatefulWidget {
  const _ShareRow({
    super.key,
    required this.expense,
    required this.share,
    required this.isMe,
    required this.iPaid,
    required this.canSettle,
    required this.isFirst,
    required this.isLast,
  });

  final ExpenseEntity expense;
  final ExpenseSplitEntity share;
  final bool isMe;
  final bool iPaid;
  final bool canSettle;
  final bool isFirst;
  final bool isLast;

  @override
  State<_ShareRow> createState() => _ShareRowState();
}

class _ShareRowState extends State<_ShareRow> {
  bool _confirming = false;

  Future<void> _settle(String amount) async {
    final bloc = context.read<TransactionDetailsBloc>();
    final l10n = context.l10n;
    final share = widget.share;
    final before = bloc.state;
    final result = CommonStatusSheet.outcomeOf<TransactionDetailsState>(
      bloc.stream,
      isSuccess: (next) => next.settledCount > before.settledCount,
      errorOf: (next) => next.settleFailureCount > before.settleFailureCount
          ? next.failure?.message(l10n) ?? l10n.errorUnexpected
          : null,
    );
    setState(() => _confirming = false);
    bloc.add(SettleShare(share.userId));
    await CommonStatusSheet.show(
      context,
      result: result,
      processingTitle: l10n.settlingTitle,
      processingMessage: !widget.iPaid
          ? l10n.settlingMine
          : l10n.settlingOther(share.person.displayName),
      successTitle: l10n.settledTitle,
      successMessage: l10n.settledMessage(amount),
      buttonText: l10n.statusDone,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final expense = widget.expense;
    final share = widget.share;
    final isPayer = share.userId == expense.payer.id;
    final settled = isPayer || share.isPaid;
    final amount = MoneyFormat.amount(share.amountMinor);
    final status = expense.isSettlement
        ? l10n.shareReceived
        : isPayer
        ? l10n.sharePaidOwn
        : share.isPaid
        ? l10n.shareSettled
        : l10n.shareOwes(expense.payer.firstName);
    return Padding(
      padding: EdgeInsets.only(
        top: widget.isFirst ? 0 : AppSize.padding_12,
        bottom: widget.isLast ? 0 : AppSize.padding_12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CommonAvatar(initials: share.person.initials),
              const SizedBox(width: AppSize.space_12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.isMe ? l10n.youLabel : share.person.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_14,
                        fontWeight: FontWeight.w500,
                        color: colors.text,
                      ),
                    ),
                    Text(
                      status,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_12,
                        color: settled ? colors.mintDeep : colors.danger,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSize.space_8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    amount,
                    style:
                        AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_14,
                          fontWeight: FontWeight.w500,
                          color: share.isPaid && !isPayer
                              ? colors.textMuted
                              : colors.text,
                        ).copyWith(
                          decoration: share.isPaid && !isPayer
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                  ),
                  if (share.isPaid && !isPayer)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSize.padding_4),
                      child: Icon(
                        LucideIcons.circleCheck,
                        size: AppSize.icon_16,
                        color: colors.mintDeep,
                      ),
                    ),
                ],
              ),
            ],
          ),
          if (widget.canSettle)
            Padding(
              padding: const EdgeInsets.only(
                top: AppSize.padding_10,
                left: AppSize.padding_52,
              ),
              child: _confirming
                  ? Row(
                      children: [
                        Expanded(
                          child: _PillButton(
                            label: l10n.cancel,
                            background: colors.surface,
                            foreground: colors.text,
                            onTap: () => setState(() => _confirming = false),
                          ),
                        ),
                        const SizedBox(width: AppSize.space_8),
                        Expanded(
                          child: _PillButton(
                            label: l10n.confirmAmount(amount),
                            background: colors.ink,
                            foreground: colors.textOnInk,
                            onTap: () => _settle(amount),
                          ),
                        ),
                      ],
                    )
                  : Align(
                      alignment: Alignment.centerLeft,
                      child: _PillButton(
                        label: widget.iPaid
                            ? l10n.markAsReceived
                            : l10n.settleMyShare,
                        background: colors.mint.withValues(
                          alpha: AppSize.opacity_40,
                        ),
                        foreground: colors.mintDeep,
                        isCompact: true,
                        onTap: () => setState(() => _confirming = true),
                      ),
                    ),
            ),
        ],
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onTap,
    this.isCompact = false,
  });

  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isCompact ? AppSize.padding_12 : AppSize.padding_8,
            vertical: isCompact ? AppSize.padding_6 : AppSize.padding_8,
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_12,
              fontWeight: FontWeight.w500,
              color: foreground,
            ),
          ),
        ),
      ),
    );
  }
}
