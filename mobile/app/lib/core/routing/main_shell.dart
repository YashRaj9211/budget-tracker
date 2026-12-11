import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_bottom_nav.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/routing/app_tab.dart';

/// Tab screens with the floating bottom bar over them. Each tab keeps its
/// own navigation stack.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: navigationShell),
          Positioned(
            left: AppSize.padding_16,
            right: AppSize.padding_16,
            bottom: AppSize.padding_16,
            child: SafeArea(
              top: false,
              child: CommonBottomNav(
                currentIndex: navigationShell.currentIndex,
                onSelected: _onSelected,
                items: [
                  for (final tab in AppTab.values)
                    CommonBottomNavItem(icon: tab.icon, label: tab.label(l10n)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
