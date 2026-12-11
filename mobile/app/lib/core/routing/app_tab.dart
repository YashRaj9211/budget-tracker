import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/l10n/generated/app_localizations.dart';

/// Bottom bar tabs, in bar order (`docs/ANALYSIS.md` C8).
enum AppTab {
  home('home', LucideIcons.house),
  split('split', LucideIcons.slidersVertical),
  friends('friends', LucideIcons.userCheck),
  analytics('analytics', LucideIcons.chartColumn),
  profile('profile', LucideIcons.user);

  const AppTab(this.value, this.icon);

  final String value;
  final IconData icon;

  static AppTab fromString(String? value) {
    for (final tab in values) {
      if (tab.value == value) {
        return tab;
      }
    }
    return home;
  }

  String label(AppLocalizations l10n) => switch (this) {
    AppTab.home => l10n.tabHome,
    AppTab.split => l10n.tabSplit,
    AppTab.friends => l10n.tabFriends,
    AppTab.analytics => l10n.tabAnalytics,
    AppTab.profile => l10n.tabProfile,
  };
}
