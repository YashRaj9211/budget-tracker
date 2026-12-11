import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_category_icon.dart';
import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/domain/category_suggestion.dart';
import 'package:flutter_app/core/domain/entities/sync_state.dart';
import 'package:flutter_app/core/domain/feed.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/utils/date_format.dart';
import 'package:flutter_app/core/utils/money_format.dart';

/// `TransactionCard.tsx`. Tapping opens the details screen (the web's
/// inline icon buttons are too small for touch, `05-screens.md`).
class TransactionRow extends StatelessWidget {
  const TransactionRow({
    super.key,
    required this.item,
    this.categoryName,
    this.onTap,
  });

  final FeedItem item;
  final String? categoryName;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final expense = item.expense;
    final visual = CategorySuggestion.visualFor(
      category: categoryName,
      description: expense.description,
      isIncome: item.isIncome,
      isSplit: expense.isSplit,
    );
    final radius = BorderRadius.circular(AppSize.radius_16);
    return Material(
      color: AppColors.transparent,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSize.padding_10,
            vertical: AppSize.padding_10,
          ),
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
                    const SizedBox(height: AppSize.space_4),
                    Wrap(
                      spacing: AppSize.space_4,
                      runSpacing: AppSize.space_4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (categoryName case final name?)
                          _MiniChip(label: name),
                        if (expense.isSplit)
                          _MiniChip(
                            label: l10n.chipSplit,
                            icon: LucideIcons.users,
                            foreground: colors.lavenderDeep,
                          ),
                        if (!expense.isSplit &&
                            !item.isIncome &&
                            !expense.includeInBudget)
                          _MiniChip(
                            label: l10n.chipNotInBudget,
                            icon: LucideIcons.eyeOff,
                          ),
                        if (_syncLabel(context, expense.syncState)
                            case final label?)
                          _MiniChip(
                            label: label,
                            icon: LucideIcons.cloudOff,
                            foreground: colors.danger,
                            background: colors.dangerSoft,
                          ),
                        _Time(text: AppDateFormat.time(expense.createdAt)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSize.space_12),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: AppSize.width_70),
                child: _Amount(item: item),
              ),
            ],
          ),
        ),
      ),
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

class _Amount extends StatelessWidget {
  const _Amount({required this.item});

  final FeedItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          MoneyFormat.signed(item.amountMinor, positive: item.isIncome),
          maxLines: 1,
          style: AppFontStyles.appFont(
            fontSize: AppSize.fontSize_15,
            fontWeight: FontWeight.w500,
            color: item.isIncome ? colors.mintDeep : colors.text,
          ),
        ),
        if (note != null)
          Text(
            note,
            maxLines: 1,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_11,
              fontWeight:
                  item.note == FeedNote.lent || item.note == FeedNote.youOwe
                  ? FontWeight.w500
                  : FontWeight.w400,
              color: noteColor,
            ),
          ),
      ],
    );
  }
}

class _MiniChip extends StatelessWidget {
  const _MiniChip({
    required this.label,
    this.icon,
    this.foreground,
    this.background,
  });

  final String label;
  final IconData? icon;
  final Color? foreground;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = foreground ?? colors.textMuted;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSize.padding_6,
        vertical: AppSize.padding_2,
      ),
      decoration: BoxDecoration(
        color: background ?? colors.surface,
        borderRadius: BorderRadius.circular(AppSize.radius_full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: AppSize.icon_10, color: color),
            const SizedBox(width: AppSize.space_4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_10_5,
                fontWeight: FontWeight.w500,
                color: color,
                height: AppSize.lineHeight_none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Time extends StatelessWidget {
  const _Time({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.textMuted;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(LucideIcons.clock, size: AppSize.icon_10, color: color),
        const SizedBox(width: AppSize.space_2),
        Text(
          text,
          maxLines: 1,
          style: AppFontStyles.appFont(
            fontSize: AppSize.fontSize_10_5,
            color: color,
          ),
        ),
      ],
    );
  }
}
