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

/// Floating ink pill bar (`BottomNav.tsx`). The active tab is a mint pill
/// with icon and label; the label is hidden on very narrow screens.
class CommonBottomNav extends StatelessWidget {
  const CommonBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onSelected,
  });

  final List<CommonBottomNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final showLabel =
        MediaQuery.sizeOf(context).width >= AppSize.bottomNavLabelMinWidth;
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSize.width_420),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: context.colors.ink,
            borderRadius: BorderRadius.circular(AppSize.radius_30),
          ),
          child: SizedBox(
            height: AppSize.height_60,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSize.padding_6,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var index = 0; index < items.length; index++)
                    _NavItem(
                      key: ValueKey(index),
                      item: items[index],
                      isActive: index == currentIndex,
                      showLabel: showLabel,
                      onTap: () => onSelected(index),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    super.key,
    required this.item,
    required this.isActive,
    required this.showLabel,
    required this.onTap,
  });

  final CommonBottomNavItem item;
  final bool isActive;
  final bool showLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = isActive ? colors.ink : colors.textOnInk;
    final hasLabel = isActive && showLabel;
    return Semantics(
      button: true,
      selected: isActive,
      label: item.label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          // 2 px around the 44 px pill: a 48 × 60 touch target.
          padding: const EdgeInsets.symmetric(
            horizontal: AppSize.padding_2,
            vertical: AppSize.padding_8,
          ),
          child: AnimatedContainer(
            duration: AppDurations.normal,
            curve: Curves.easeOut,
            height: AppSize.height_44,
            constraints: const BoxConstraints(minWidth: AppSize.width_44),
            padding: EdgeInsets.symmetric(
              horizontal: hasLabel ? AppSize.padding_16 : 0,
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
                if (hasLabel) ...[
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
      ),
    );
  }
}
