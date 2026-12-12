import 'dart:ui';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_bottom_nav.dart';
import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_durations.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/routing/app_tab.dart';

/// Tab screens with the floating bottom bar over them. Each tab keeps its
/// own navigation stack.
class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  /// Tabs shown in the bar itself; the rest live in the "+" panel.
  static final List<int> _primary = [
    AppTab.home.index,
    AppTab.split.index,
    AppTab.analytics.index,
  ];

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  bool _open = false;

  void _setOpen(bool value) => setState(() => _open = value);

  void _onSelected(int index) {
    final shell = widget.navigationShell;
    shell.goBranch(index, initialLocation: index == shell.currentIndex);
    _setOpen(false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      canPop: !_open,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _setOpen(false);
        }
      },
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(child: widget.navigationShell),
            Positioned.fill(
              child: IgnorePointer(
                ignoring: !_open,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _setOpen(false),
                  child: TweenAnimationBuilder<double>(
                    duration: AppDurations.normal,
                    tween: Tween(end: _open ? 1 : 0),
                    builder: (context, t, _) => t == 0
                        ? const SizedBox.shrink()
                        : BackdropFilter(
                            filter: ImageFilter.blur(
                              sigmaX: AppSize.blur_12 * t,
                              sigmaY: AppSize.blur_12 * t,
                            ),
                            child: ColoredBox(
                              color: AppColors.scrim.withValues(
                                alpha: AppSize.opacity_30 * t,
                              ),
                            ),
                          ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: AppSize.padding_16,
              right: AppSize.padding_16,
              bottom: AppSize.padding_16,
              child: SafeArea(
                top: false,
                child: CommonBottomNav(
                  currentIndex: widget.navigationShell.currentIndex,
                  primaryIndices: MainShell._primary,
                  isOpen: _open,
                  onSelected: _onSelected,
                  onToggle: () => _setOpen(!_open),
                  items: [
                    for (final tab in AppTab.values)
                      CommonBottomNavItem(
                        icon: tab.icon,
                        label: tab.label(l10n),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
