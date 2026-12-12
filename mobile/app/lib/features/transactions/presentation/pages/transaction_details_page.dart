import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_button.dart';
import 'package:flutter_app/common_components/common_card.dart';
import 'package:flutter_app/common_components/common_category_icon.dart';
import 'package:flutter_app/common_components/common_circular_progress_indicator.dart';
import 'package:flutter_app/common_components/common_confirmation_dialog.dart';
import 'package:flutter_app/common_components/common_empty_view.dart';
import 'package:flutter_app/common_components/common_icon_button.dart';
import 'package:flutter_app/common_components/common_snackbar.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/domain/category_suggestion.dart';
import 'package:flutter_app/core/domain/entities/expense_entity.dart';
import 'package:flutter_app/core/domain/entities/sync_state.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/extensions/failure_message_extension.dart';
import 'package:flutter_app/core/routing/app_router.dart';
import 'package:flutter_app/core/utils/date_format.dart';
import 'package:flutter_app/core/utils/money_format.dart';
import 'package:flutter_app/features/transactions/presentation/bloc/transaction_details_bloc.dart';
import 'package:flutter_app/features/transactions/presentation/bloc/transaction_details_event.dart';
import 'package:flutter_app/features/transactions/presentation/bloc/transaction_details_state.dart';
import 'package:flutter_app/features/transactions/presentation/pages/transaction_form_sheet.dart';

/// `/transaction/:id` for personal and income records.
class TransactionDetailsPage extends StatefulWidget {
  const TransactionDetailsPage({super.key, required this.transactionId});

  final String transactionId;

  @override
  State<TransactionDetailsPage> createState() => _TransactionDetailsPageState();
}

class _TransactionDetailsPageState extends State<TransactionDetailsPage> {
  @override
  void initState() {
    super.initState();
    context.read<TransactionDetailsBloc>().add(
      WatchTransaction(widget.transactionId),
    );
  }

  @override
  Widget build(BuildContext context) => const _TransactionDetailsView();
}

class _TransactionDetailsView extends StatelessWidget {
  const _TransactionDetailsView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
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
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSize.padding_12,
                  AppSize.padding_12,
                  AppSize.padding_12,
                  0,
                ),
                child: Row(
                  children: [
                    CommonIconButton(
                      icon: LucideIcons.arrowLeft,
                      semanticLabel: l10n.goBack,
                      iconSize: AppSize.icon_18,
                      onTap: () => context.pop(),
                    ),
                    const SizedBox(width: AppSize.space_12),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          l10n.detailsTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFontStyles.appFont(
                            fontSize: AppSize.fontSize_18,
                            fontWeight: FontWeight.w500,
                            color: context.colors.text,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Expanded(child: _Body()),
            ],
          ),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<TransactionDetailsBloc, TransactionDetailsState>(
      builder: (context, state) {
        final expense = state.expense;
        if (state.status == TransactionDetailsStatus.notFound) {
          return CommonEmptyView(
            icon: LucideIcons.receiptText,
            title: l10n.transactionNotFound,
          );
        }
        if (expense == null) {
          return const Center(child: CommonCircularProgressIndicator());
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSize.padding_12,
            AppSize.padding_16,
            AppSize.padding_12,
            AppSize.padding_128,
          ),
          children: [
            _Summary(expense: expense, categoryName: state.categoryName),
            const SizedBox(height: AppSize.space_12),
            _Facts(
              expense: expense,
              categoryName: state.categoryName,
              account: state.account,
            ),
            const SizedBox(height: AppSize.space_16),
            Row(
              children: [
                Expanded(
                  child: expense.isSplit
                      ? CommonButton(
                          label: l10n.viewSplitDetails,
                          variant: CommonButtonVariant.surface,
                          leadingIcon: LucideIcons.users,
                          isUppercase: false,
                          height: AppSize.height_44,
                          labelFontSize: AppSize.fontSize_14,
                          onPressed: () => context.pushReplacementNamed(
                            AppRouter.splitExpenseDetailName,
                            pathParameters: {AppRouter.idParam: expense.id},
                          ),
                        )
                      : CommonButton(
                          label: l10n.edit,
                          variant: CommonButtonVariant.surface,
                          leadingIcon: LucideIcons.pencil,
                          isUppercase: false,
                          height: AppSize.height_44,
                          labelFontSize: AppSize.fontSize_14,
                          onPressed: () => TransactionFormSheet.show(
                            context,
                            editing: expense,
                          ),
                        ),
                ),
                const SizedBox(width: AppSize.space_12),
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
                    onPressed: () => _confirmDelete(context),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final l10n = context.l10n;
    final bloc = context.read<TransactionDetailsBloc>();
    final confirmed = await CommonConfirmationDialog.show(
      context,
      title: l10n.deleteTransactionTitle,
      message: l10n.deleteTransactionBody,
      confirmLabel: l10n.delete,
    );
    if (confirmed) {
      bloc.add(const DeleteTransaction());
    }
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.expense, required this.categoryName});

  final ExpenseEntity expense;
  final String? categoryName;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final visual = CategorySuggestion.visualFor(
      category: categoryName,
      description: expense.description,
      isIncome: expense.isIncome,
      isSplit: expense.isSplit,
    );
    return CommonCard(
      child: Column(
        children: [
          CommonCategoryIcon(visual: visual, size: AppSize.height_56),
          const SizedBox(height: AppSize.space_12),
          Text(
            expense.description,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_15,
              fontWeight: FontWeight.w500,
              color: colors.text,
            ),
          ),
          const SizedBox(height: AppSize.space_4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              MoneyFormat.signed(
                expense.amountMinor,
                positive: expense.isIncome,
              ),
              maxLines: 1,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_28,
                fontWeight: FontWeight.w600,
                color: expense.isIncome ? colors.mintDeep : colors.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Facts extends StatelessWidget {
  const _Facts({
    required this.expense,
    required this.categoryName,
    required this.account,
  });

  final ExpenseEntity expense;
  final String? categoryName;
  final String? account;

  /// `isReal` on web: "default" means no value was chosen.
  static const String _defaultValue = 'default';

  static bool _isReal(String? value) =>
      value != null && value.isNotEmpty && value.toLowerCase() != _defaultValue;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rows = [
      (l10n.detailType, expense.isIncome ? l10n.typeIncome : l10n.typeExpense),
      if (categoryName case final name? when _isReal(name))
        (l10n.detailCategory, name),
      if (account case final method? when _isReal(method))
        (l10n.detailAccount, method),
      (l10n.detailDate, AppDateFormat.long(expense.expenseDate)),
      (l10n.detailTimeAdded, AppDateFormat.time(expense.createdAt)),
      (l10n.detailCountsInBudget, expense.includeInBudget ? l10n.yes : l10n.no),
      (
        l10n.detailSync,
        expense.syncState == SyncState.synced
            ? l10n.syncDone
            : l10n.syncPending,
      ),
    ];
    final colors = context.colors;
    return CommonCard(
      isNested: true,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSize.padding_12,
        vertical: AppSize.padding_16,
      ),
      child: Column(
        children: [
          for (final (index, (label, value)) in rows.indexed) ...[
            if (index > 0)
              Divider(
                height: AppSize.space_24,
                thickness: AppSize.border_1,
                color: colors.surface,
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_13,
                    color: colors.textMuted,
                  ),
                ),
                const SizedBox(width: AppSize.space_12),
                Expanded(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppFontStyles.appFont(
                      fontSize: AppSize.fontSize_14,
                      fontWeight: FontWeight.w500,
                      color: colors.text,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
