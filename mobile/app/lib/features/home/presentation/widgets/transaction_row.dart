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
import 'package:flutter_app/core/utils/money_format.dart';

/// `TransactionCard.tsx`. Tapping swaps the amount for the inline actions:
/// edit (or view split), delete and details.
class TransactionRow extends StatefulWidget {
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

  @override
  State<TransactionRow> createState() => _TransactionRowState();
}

class _TransactionRowState extends State<TransactionRow> {
  bool _showActions = false;

  FeedItem get item => widget.item;
  String? get _realAccount {
    final name = widget.accountName;
    if (name == null || name.isEmpty || name.toLowerCase() == 'default') {
      return null;
    }
    return name;
  }

  String? get categoryName {
    final name = widget.categoryName;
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
        onTap: () => setState(() => _showActions = !_showActions),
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
                        if (_realAccount case final account?)
                          _MiniChip(label: account, icon: LucideIcons.wallet),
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
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSize.space_12),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: AppSize.width_70),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeOut,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(
                      scale: Tween<double>(
                        begin: 0.9,
                        end: 1,
                      ).animate(animation),
                      alignment: Alignment.centerRight,
                      child: child,
                    ),
                  ),
                  layoutBuilder: (current, previous) => Stack(
                    alignment: Alignment.centerRight,
                    children: [...previous, ?current],
                  ),
                  child: _showActions
                      ? _Actions(
                          key: const ValueKey('actions'),
                          isSplit: expense.isSplit,
                          onDelete: widget.onDelete,
                          onOpenDetails: widget.onOpenDetails,
                          onOpenSplit: widget.onOpenSplit,
                        )
                      : _Amount(key: const ValueKey('amount'), item: item),
                ),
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
  const _Amount({super.key, required this.item});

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
        if (note != null) ...[
          const SizedBox(height: AppSize.space_2),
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
      ],
    );
  }
}

/// The web's inline swap buttons: 28 px circles.
class _Actions extends StatelessWidget {
  const _Actions({
    super.key,
    required this.isSplit,
    this.onDelete,
    this.onOpenDetails,
    this.onOpenSplit,
  });

  final bool isSplit;
  final VoidCallback? onDelete;
  final VoidCallback? onOpenDetails;
  final VoidCallback? onOpenSplit;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (isSplit) ...[
          _ActionButton(
            icon: LucideIcons.users,
            color: colors.textMuted,
            background: colors.card,
            borderColor: colors.surface,
            onTap: onOpenSplit,
          ),
          const SizedBox(width: AppSize.space_6),
        ],
        _ActionButton(
          icon: LucideIcons.trash2,
          color: colors.danger,
          background: colors.card,
          borderColor: colors.danger.withValues(alpha: AppSize.opacity_30),
          onTap: onDelete,
        ),
        const SizedBox(width: AppSize.space_6),
        _ActionButton(
          icon: LucideIcons.info,
          color: colors.textMuted,
          background: colors.surface,
          borderColor: colors.surface,
          onTap: onOpenDetails,
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.color,
    required this.background,
    required this.borderColor,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final Color borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      shape: CircleBorder(side: BorderSide(color: borderColor)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox.square(
          dimension: AppSize.height_28,
          child: Icon(icon, size: AppSize.icon_14, color: color),
        ),
      ),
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
