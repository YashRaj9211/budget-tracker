import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_durations.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';

final class CommonBottomNavItem {
  const CommonBottomNavItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// Floating ink bar with a "+" circle (`BottomNav.tsx`). The bar shows the
/// [primaryIndices] tabs (the active one as a mint pill with its label); the
/// circle opens a panel with every tab as a tile.
class CommonBottomNav extends StatelessWidget {
  const CommonBottomNav({
    super.key,
    required this.items,
    required this.primaryIndices,
    required this.currentIndex,
    required this.isOpen,
    required this.onSelected,
    required this.onToggle,
  });

  final List<CommonBottomNavItem> items;
  final List<int> primaryIndices;
  final int currentIndex;
  final bool isOpen;
  final ValueChanged<int> onSelected;
  final VoidCallback onToggle;

  static const double _barHeight = 60;
  static const double _circleGap = 12;
  static const double _panelGap = 12;
  static const double _panelPadding = 12;
  static const double _tileHeight = 76;
  static const double _tileGap = 8;
  static const int _columns = 4;
  static const Duration _openDuration = AppDurations.slow;
  static const Curve _curve = Cubic(0.32, 0.72, 0, 1);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final rows = (items.length / _columns).ceil();
    final panelHeight =
        rows * _tileHeight + (rows - 1) * _tileGap + _panelPadding * 2;
    final secondaryActive = !primaryIndices.contains(currentIndex);
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSize.width_420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AnimatedContainer(
              duration: _openDuration,
              curve: _curve,
              height: isOpen ? panelHeight + _panelGap : 0,
              child: ClipRect(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: AnimatedOpacity(
                    duration: AppDurations.normal,
                    opacity: isOpen ? 1 : 0,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: _panelGap),
                      child: IgnorePointer(
                        ignoring: !isOpen,
                        child: Container(
                          height: panelHeight,
                          padding: const EdgeInsets.all(_panelPadding),
                          decoration: BoxDecoration(
                            color: colors.ink,
                            borderRadius: BorderRadius.circular(
                              AppSize.radius_28,
                            ),
                          ),
                          child: GridView.count(
                            physics: const NeverScrollableScrollPhysics(),
                            padding: EdgeInsets.zero,
                            crossAxisCount: _columns,
                            mainAxisSpacing: _tileGap,
                            crossAxisSpacing: _tileGap,
                            mainAxisExtent: _tileHeight,
                            childAspectRatio: 1,
                            children: [
                              for (var i = 0; i < items.length; i++)
                                _Tile(
                                  item: items[i],
                                  isActive: i == currentIndex,
                                  onTap: () => onSelected(i),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: _barHeight,
              child: Stack(
                children: [
                  AnimatedPositioned(
                    duration: _openDuration,
                    curve: _curve,
                    left: 0,
                    top: 0,
                    bottom: 0,
                    right: isOpen ? 0 : _barHeight + _circleGap,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.ink,
                        borderRadius: BorderRadius.circular(AppSize.radius_30),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    top: 0,
                    bottom: 0,
                    width: _barHeight,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.ink,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    right: _barHeight + _circleGap,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSize.padding_8,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          for (final index in primaryIndices)
                            _BarItem(
                              key: ValueKey(index),
                              item: items[index],
                              isActive: index == currentIndex,
                              onTap: () => onSelected(index),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    top: 0,
                    bottom: 0,
                    width: _barHeight,
                    child: _PlusButton(
                      isOpen: isOpen,
                      isHighlighted: secondaryActive,
                      onTap: onToggle,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarItem extends StatelessWidget {
  const _BarItem({
    super.key,
    required this.item,
    required this.isActive,
    required this.onTap,
  });

  final CommonBottomNavItem item;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = isActive ? colors.ink : colors.textOnInk;
    return Semantics(
      button: true,
      selected: isActive,
      label: item.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppDurations.normal,
          curve: Curves.easeOut,
          height: AppSize.height_44,
          constraints: const BoxConstraints(minWidth: AppSize.width_44),
          padding: EdgeInsets.symmetric(
            horizontal: isActive ? AppSize.padding_16 : 0,
          ),
          decoration: BoxDecoration(
            color: isActive ? colors.mint : AppColors.transparent,
            borderRadius: BorderRadius.circular(AppSize.radius_full),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(item.icon, size: AppSize.icon_20, color: foreground),
              if (isActive) ...[
                const SizedBox(width: AppSize.space_8),
                Text(
                  item.label,
                  maxLines: 1,
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_14,
                    fontWeight: FontWeight.w600,
                    color: foreground,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PlusButton extends StatelessWidget {
  const _PlusButton({
    required this.isOpen,
    required this.isHighlighted,
    required this.onTap,
  });

  final bool isOpen;
  final bool isHighlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final background = isOpen
        ? AppColors.white100
        : isHighlighted
        ? colors.mint
        : colors.inkSoft;
    final foreground = isOpen || isHighlighted ? colors.ink : colors.textOnInk;
    return Semantics(
      button: true,
      expanded: isOpen,
      label: isOpen ? context.l10n.closeMenu : context.l10n.openMenu,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: AnimatedContainer(
            duration: AppDurations.normal,
            width: AppSize.width_44,
            height: AppSize.height_44,
            decoration: BoxDecoration(
              color: background,
              shape: BoxShape.circle,
            ),
            child: AnimatedSwitcher(
              duration: AppDurations.normal,
              transitionBuilder: (child, animation) => RotationTransition(
                turns: Tween<double>(begin: 0.75, end: 1).animate(animation),
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: Icon(
                isOpen ? LucideIcons.x : LucideIcons.layoutGrid,
                key: ValueKey(isOpen),
                size: AppSize.icon_20,
                color: foreground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.item,
    required this.isActive,
    required this.onTap,
  });

  final CommonBottomNavItem item;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = isActive ? colors.ink : AppColors.white100;
    return Semantics(
      button: true,
      selected: isActive,
      label: item.label,
      excludeSemantics: true,
      child: Material(
        color: isActive ? colors.mint : AppColors.white10,
        borderRadius: BorderRadius.circular(AppSize.radius_16),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSize.radius_16),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(item.icon, size: AppSize.icon_20, color: foreground),
              const SizedBox(height: AppSize.space_6),
              Text(
                item.label,
                maxLines: 1,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_11,
                  fontWeight: FontWeight.w500,
                  color: foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
