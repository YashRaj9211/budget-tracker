import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_app_bar.dart';
import 'package:flutter_app/common_components/common_avatar.dart';
import 'package:flutter_app/common_components/common_button.dart';
import 'package:flutter_app/common_components/common_card.dart';
import 'package:flutter_app/common_components/common_chip.dart';
import 'package:flutter_app/common_components/common_circular_progress_indicator.dart';
import 'package:flutter_app/common_components/common_confirmation_dialog.dart';
import 'package:flutter_app/common_components/common_empty_view.dart';
import 'package:flutter_app/common_components/common_snackbar.dart';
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
            _PayerCard(expense: expense, myId: myId),
            const SizedBox(height: AppSize.space_16),
            _Shares(expense: expense, myId: myId),
            const SizedBox(height: AppSize.space_24),
            CommonButton(
              label: l10n.delete,
              variant: CommonButtonVariant.dangerOutline,
              isUppercase: false,
              isLoading: state.status == TransactionDetailsStatus.deleting,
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
    final bloc = context.read<TransactionDetailsBloc>();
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
              for (final share in expense.splits)
                Padding(
                  key: ValueKey(share.id),
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSize.padding_8,
                  ),
                  child: Row(
                    children: [
                      CommonAvatar(initials: share.person.initials),
                      const SizedBox(width: AppSize.space_12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              share.userId == myId
                                  ? l10n.youLabel
                                  : share.person.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppFontStyles.appFont(
                                fontSize: AppSize.fontSize_14,
                                fontWeight: FontWeight.w500,
                                color: colors.text,
                              ),
                            ),
                            Text(
                              share.userId == expense.payer.id
                                  ? l10n.sharePaidOwn
                                  : share.isPaid
                                  ? l10n.shareSettled
                                  : l10n.shareOwes(expense.payer.firstName),
                              style: AppFontStyles.appFont(
                                fontSize: AppSize.fontSize_12,
                                color: colors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        MoneyFormat.amount(share.amountMinor),
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_14,
                          fontWeight: FontWeight.w500,
                          color: colors.text,
                        ),
                      ),
                      if (!expense.isSettlement &&
                          !share.isPaid &&
                          share.userId != expense.payer.id &&
                          (share.userId == myId || iPaid))
                        TextButton(
                          onPressed: () async {
                            final confirmed =
                                await CommonConfirmationDialog.show(
                                  context,
                                  title: l10n.settleShareTitle,
                                  message: l10n.settleShareBody,
                                  confirmLabel: share.userId == myId
                                      ? l10n.settleMyShare
                                      : l10n.markAsReceived,
                                  isDestructive: false,
                                );
                            if (confirmed) {
                              bloc.add(SettleShare(share.userId));
                            }
                          },
                          child: Text(
                            share.userId == myId
                                ? l10n.settleMyShare
                                : l10n.markAsReceived,
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
