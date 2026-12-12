import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_category_icon.dart';
import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_durations.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/domain/category_suggestion.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';

/// The look of one transaction row (`TransactionCardView.tsx`), shared by the
/// home list and the group expense list. It knows nothing about the data:
/// callers pass the icon, title, chips, amount and the action buttons.
/// Tapping the row swaps the amount for the actions.
class CommonTransactionCard extends StatefulWidget {
  const CommonTransactionCard({
    super.key,
    required this.visual,
    required this.title,
    this.subtitle,
    this.chips = const [],
    this.amount,
    this.amountColor,
    this.note,
    this.noteColor,
    this.noteBold = false,
    required this.actionsBuilder,
  });

  final CategoryVisual visual;
  final String title;

  /// Small grey line under the title, e.g. "Rahul paid ₹1,200".
  final String? subtitle;
  final List<Widget> chips;

  /// Main figure on the right. Leave null to show only [note].
  final String? amount;
  final Color? amountColor;

  /// Small line under the amount, e.g. "You owe".
  final String? note;
  final Color? noteColor;
  final bool noteBold;

  /// Buttons shown in place of the amount after a tap. `close` swaps back.
  final List<Widget> Function(VoidCallback close) actionsBuilder;

  @override
  State<CommonTransactionCard> createState() => _CommonTransactionCardState();
}

class _CommonTransactionCardState extends State<CommonTransactionCard> {
  bool _showActions = false;

  void _close() => setState(() => _showActions = false);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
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
              CommonCategoryIcon(visual: widget.visual),
              const SizedBox(width: AppSize.space_12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_14,
                        fontWeight: FontWeight.w500,
                        color: colors.text,
                      ),
                    ),
                    if (widget.subtitle case final subtitle?) ...[
                      const SizedBox(height: AppSize.space_2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_12,
                          color: colors.textMuted,
                        ),
                      ),
                    ],
                    if (widget.chips.isNotEmpty) ...[
                      const SizedBox(height: AppSize.space_4),
                      Wrap(
                        spacing: AppSize.space_4,
                        runSpacing: AppSize.space_4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: widget.chips,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSize.space_12),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: AppSize.width_70),
                child: AnimatedSwitcher(
                  duration: AppDurations.medium,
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
                      ? Row(
                          key: const ValueKey('actions'),
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            for (final (i, action)
                                in widget.actionsBuilder(_close).indexed) ...[
                              if (i > 0) const SizedBox(width: AppSize.space_6),
                              action,
                            ],
                          ],
                        )
                      : _Amount(
                          key: const ValueKey('amount'),
                          amount: widget.amount,
                          amountColor: widget.amountColor ?? colors.text,
                          note: widget.note,
                          noteColor: widget.noteColor ?? colors.textMuted,
                          noteBold: widget.noteBold,
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Amount extends StatelessWidget {
  const _Amount({
    super.key,
    required this.amount,
    required this.amountColor,
    required this.note,
    required this.noteColor,
    required this.noteBold,
  });

  final String? amount;
  final Color amountColor;
  final String? note;
  final Color noteColor;
  final bool noteBold;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (amount case final text?)
          Text(
            text,
            maxLines: 1,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_15,
              fontWeight: FontWeight.w500,
              color: amountColor,
            ),
          ),
        if (note case final text?) ...[
          if (amount != null) const SizedBox(height: AppSize.space_2),
          Text(
            text,
            maxLines: 1,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_11,
              fontWeight: noteBold ? FontWeight.w500 : FontWeight.w400,
              color: noteColor,
            ),
          ),
        ],
      ],
    );
  }
}

/// The web's inline swap buttons: 28 px circles.
class CommonTransactionAction extends StatelessWidget {
  const CommonTransactionAction({
    super.key,
    required this.icon,
    required this.color,
    required this.background,
    required this.borderColor,
    required this.onTap,
    this.tooltip,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final Color borderColor;
  final VoidCallback? onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final button = Material(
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
    return tooltip == null ? button : Tooltip(message: tooltip, child: button);
  }
}

/// Small pill under the title (category, account, Split, ...).
class CommonTransactionChip extends StatelessWidget {
  const CommonTransactionChip({
    super.key,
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
