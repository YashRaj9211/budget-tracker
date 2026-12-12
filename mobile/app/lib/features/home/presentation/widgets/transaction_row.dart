import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_transaction_card.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/domain/category_suggestion.dart';
import 'package:flutter_app/core/domain/entities/sync_state.dart';
import 'package:flutter_app/core/domain/feed.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/utils/money_format.dart';

/// `TransactionCard.tsx`: one of the user's own transactions drawn with
/// [CommonTransactionCard]. Actions: view split, delete and details.
class TransactionRow extends StatelessWidget {
  const TransactionRow({
    super.key,
    required this.item,
    this.categoryName,
    this.accountName,
    this.onDelete,
    this.onOpenDetails,
    this.onOpenSplit,
  });

  final FeedItem item;
  final String? categoryName;
  final String? accountName;
  final VoidCallback? onDelete;
  final VoidCallback? onOpenDetails;
  final VoidCallback? onOpenSplit;

  static String? _real(String? name) {
    if (name == null || name.isEmpty || name.toLowerCase() == 'default') {
      return null;
    }
    return name;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final expense = item.expense;
    final category = _real(categoryName);
    final account = _real(accountName);
    final visual = CategorySuggestion.visualFor(
      category: category,
      description: expense.description,
      isIncome: item.isIncome,
      isSplit: expense.isSplit,
    );
    final (note, noteColor) = switch (item.note) {
      FeedNote.none => (null, colors.textMuted),
      FeedNote.lent => (
        l10n.feedLent(MoneyFormat.amount(item.noteAmountMinor)),
        colors.lavenderDeep,
      ),
      FeedNote.youOwe => (l10n.feedYouOwe, colors.danger),
      FeedNote.settled => (l10n.feedSettled, colors.textMuted),
      FeedNote.notSplit => (l10n.feedNotSplit, colors.textMuted),
    };
    return CommonTransactionCard(
      visual: visual,
      title: expense.description,
      amount: MoneyFormat.signed(item.amountMinor, positive: item.isIncome),
      amountColor: item.isIncome ? colors.mintDeep : colors.text,
      note: note,
      noteColor: noteColor,
      noteBold: item.note == FeedNote.lent || item.note == FeedNote.youOwe,
      chips: [
        if (category != null) CommonTransactionChip(label: category),
        if (account != null)
          CommonTransactionChip(label: account, icon: LucideIcons.wallet),
        if (expense.isSplit)
          CommonTransactionChip(
            label: l10n.chipSplit,
            icon: LucideIcons.users,
            foreground: colors.lavenderDeep,
          ),
        if (!expense.isSplit && !item.isIncome && !expense.includeInBudget)
          CommonTransactionChip(
            label: l10n.chipNotInBudget,
            icon: LucideIcons.eyeOff,
          ),
        if (_syncLabel(context, expense.syncState) case final label?)
          CommonTransactionChip(
            label: label,
            icon: LucideIcons.cloudOff,
            foreground: colors.danger,
            background: colors.dangerSoft,
          ),
      ],
      actionsBuilder: (_) => [
        if (expense.isSplit)
          CommonTransactionAction(
            icon: LucideIcons.users,
            color: colors.textMuted,
            background: colors.card,
            borderColor: colors.surface,
            onTap: onOpenSplit,
          ),
        CommonTransactionAction(
          icon: LucideIcons.trash2,
          color: colors.danger,
          background: colors.card,
          borderColor: colors.danger.withValues(alpha: AppSize.opacity_30),
          onTap: onDelete,
        ),
        CommonTransactionAction(
          icon: LucideIcons.info,
          color: colors.textMuted,
          background: colors.surface,
          borderColor: colors.surface,
          onTap: onOpenDetails,
        ),
      ],
    );
  }

  static String? _syncLabel(BuildContext context, SyncState state) {
    final l10n = context.l10n;
    return switch (state) {
      SyncState.synced => null,
      SyncState.pendingCreate ||
      SyncState.pendingUpdate ||
      SyncState.pendingDelete => l10n.chipNotSynced,
      SyncState.failed => l10n.chipSyncFailed,
      SyncState.conflict => l10n.chipChangedElsewhere,
    };
  }
}
