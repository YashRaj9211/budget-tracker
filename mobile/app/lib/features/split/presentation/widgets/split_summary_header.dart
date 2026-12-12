import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/utils/money_format.dart';
import 'package:flutter_app/features/split/presentation/bloc/split_bloc.dart';
import 'package:flutter_app/features/split/presentation/pages/create_group_sheet.dart';
import 'package:flutter_app/features/split/presentation/pages/split_form_sheet.dart';

/// "Split expenses" title with "+ Group" / "+ Split" (`Split.tsx`), shown on
/// the Split tab and above an open group.
class SplitTitleRow extends StatelessWidget {
  const SplitTitleRow({super.key, this.showSplitButton = true});

  /// The web hides "+ Split" while a group is open.
  final bool showSplitButton;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return Row(
      children: [
        Icon(LucideIcons.scale, size: AppSize.icon_20, color: colors.textMuted),
        const SizedBox(width: AppSize.space_6),
        Expanded(
          child: Text(
            l10n.splitExpensesTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_18,
              fontWeight: FontWeight.w500,
              color: colors.text,
            ),
          ),
        ),
        const SizedBox(width: AppSize.space_8),
        _SmallButton(
          label: l10n.addGroup,
          isPrimary: false,
          onTap: () => CreateGroupSheet.show(context),
        ),
        if (showSplitButton) ...[
          const SizedBox(width: AppSize.space_6),
          _SmallButton(
            label: l10n.addSplit,
            isPrimary: true,
            onTap: () => SplitFormSheet.show(context),
          ),
        ],
      ],
    );
  }
}

class _SmallButton extends StatelessWidget {
  const _SmallButton({
    required this.label,
    required this.isPrimary,
    required this.onTap,
  });

  final String label;
  final bool isPrimary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = isPrimary ? colors.textOnInk : colors.text;
    return Material(
      color: isPrimary ? colors.ink : colors.surface,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.height_36),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSize.padding_14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  LucideIcons.plus,
                  size: AppSize.icon_14,
                  color: foreground,
                ),
                const SizedBox(width: AppSize.space_4),
                Text(
                  label,
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_12,
                    fontWeight: FontWeight.w500,
                    color: foreground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Lent / owe / net tiles (`Split.tsx`): signed amounts in mint or red.
class SplitSummaryTiles extends StatelessWidget {
  const SplitSummaryTiles({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final overview = context.select((SplitBloc bloc) => bloc.state.overview);
    final lent = overview?.lentMinor ?? 0;
    final owe = overview?.oweMinor ?? 0;
    final net = overview?.netMinor ?? 0;
    String signed(int amount, String sign) => amount == 0
        ? MoneyFormat.rounded(0)
        : '$sign${MoneyFormat.rounded(amount.abs())}';
    return Row(
      children: [
        Expanded(
          child: _Tile(
            background: colors.mint,
            icon: LucideIcons.arrowUpRight,
            iconColor: colors.mintDeep,
            label: l10n.youLent,
            value: signed(lent, '+'),
            valueColor: colors.mintDeep,
          ),
        ),
        const SizedBox(width: AppSize.space_8),
        Expanded(
          child: _Tile(
            background: owe > 0 ? colors.dangerSoft : colors.surface,
            icon: LucideIcons.arrowDownRight,
            iconColor: owe > 0 ? colors.danger : colors.textMuted,
            label: l10n.youOwe,
            value: signed(owe, '-'),
            valueColor: owe > 0 ? colors.danger : colors.text,
          ),
        ),
        const SizedBox(width: AppSize.space_8),
        Expanded(
          child: _Tile(
            background: colors.card,
            label: l10n.netTotal,
            value: net > 0
                ? signed(net, '+')
                : net < 0
                ? signed(net, '-')
                : MoneyFormat.rounded(0),
            valueColor: net > 0
                ? colors.mintDeep
                : net < 0
                ? colors.danger
                : colors.text,
          ),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.background,
    required this.label,
    required this.value,
    required this.valueColor,
    this.icon,
    this.iconColor,
  });

  final Color background;
  final String label;
  final String value;
  final Color valueColor;
  final IconData? icon;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSize.padding_6,
        vertical: AppSize.padding_12,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppSize.radius_20),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: AppSize.icon_12, color: iconColor),
                const SizedBox(width: AppSize.space_4),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_10_5,
                    color: colors.textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSize.space_4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_17,
                fontWeight: FontWeight.w500,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
