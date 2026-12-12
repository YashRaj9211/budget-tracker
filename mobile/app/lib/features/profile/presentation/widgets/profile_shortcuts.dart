import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_card.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/routing/app_router.dart';
import 'package:flutter_app/core/routing/app_tab.dart';

/// "Management shortcuts": two columns of tappable cards.
class ProfileShortcuts extends StatelessWidget {
  const ProfileShortcuts({super.key});

  static const int _columns = 2;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shortcuts = [
      _Shortcut(
        icon: LucideIcons.slidersVertical,
        routeName: AppRouter.budgetName,
        label: l10n.budgetSettingsTitle,
        caption: l10n.shortcutBudgetCaption,
        variant: CommonCardVariant.lavender,
        isTab: false,
      ),
      _Shortcut(
        icon: LucideIcons.receipt,
        routeName: AppRouter.splitName,
        label: l10n.shortcutSplitLabel,
        caption: l10n.shortcutSplitCaption,
      ),
      _Shortcut(
        icon: AppTab.friends.icon,
        routeName: AppRouter.friendsName,
        label: l10n.shortcutFriendsLabel,
        caption: l10n.shortcutFriendsCaption,
      ),
      _Shortcut(
        icon: AppTab.analytics.icon,
        routeName: AppRouter.analyticsName,
        label: l10n.shortcutAnalyticsLabel,
        caption: l10n.shortcutAnalyticsCaption,
      ),
    ];
    final rows = <List<_Shortcut>>[
      for (var start = 0; start < shortcuts.length; start += _columns)
        shortcuts.skip(start).take(_columns).toList(),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSize.padding_4),
          child: Text(
            l10n.managementShortcuts,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_12,
              color: context.colors.textMuted,
            ),
          ),
        ),
        const SizedBox(height: AppSize.space_12),
        for (final (index, row) in rows.indexed) ...[
          if (index > 0) const SizedBox(height: AppSize.space_12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var column = 0; column < _columns; column++) ...[
                  if (column > 0) const SizedBox(width: AppSize.space_12),
                  Expanded(
                    child: column < row.length
                        ? _ShortcutCard(shortcut: row[column])
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

final class _Shortcut {
  const _Shortcut({
    required this.icon,
    required this.routeName,
    required this.label,
    required this.caption,
    this.variant = CommonCardVariant.white,
    this.isTab = true,
  });

  final IconData icon;
  final String routeName;
  final String label;
  final String caption;
  final CommonCardVariant variant;

  /// Tabs are switched with `goNamed`; other screens are pushed.
  final bool isTab;
}

class _ShortcutCard extends StatelessWidget {
  const _ShortcutCard({required this.shortcut});

  final _Shortcut shortcut;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      child: CommonCard(
        isNested: true,
        variant: shortcut.variant,
        onTap: () => shortcut.isTab
            ? context.goNamed(shortcut.routeName)
            : context.pushNamed(shortcut.routeName),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: AppSize.height_32,
              height: AppSize.height_32,
              decoration: BoxDecoration(
                color: shortcut.variant == CommonCardVariant.white
                    ? colors.surface
                    : colors.fg.withValues(alpha: AppSize.opacity_10),
                shape: BoxShape.circle,
              ),
              child: Icon(
                shortcut.icon,
                size: AppSize.icon_16,
                color: colors.text,
              ),
            ),
            const SizedBox(height: AppSize.space_8),
            Text(
              shortcut.label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_14,
                fontWeight: FontWeight.w500,
                color: colors.text,
              ),
            ),
            const SizedBox(height: AppSize.space_8),
            Text(
              shortcut.caption,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_12,
                color: colors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
