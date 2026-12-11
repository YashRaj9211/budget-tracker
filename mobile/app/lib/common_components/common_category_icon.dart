import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/domain/category_suggestion.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';

/// Round category tile (`indianCategoryIcons.tsx`): a tinted circle with
/// the matching Lucide icon.
class CommonCategoryIcon extends StatelessWidget {
  const CommonCategoryIcon({
    super.key,
    required this.visual,
    this.size = AppSize.width_40,
  });

  final CategoryVisual visual;
  final double size;

  static IconData iconFor(CategoryIcon icon) => switch (icon) {
    CategoryIcon.coffee => LucideIcons.coffee,
    CategoryIcon.utensils => LucideIcons.utensils,
    CategoryIcon.shoppingCart => LucideIcons.shoppingCart,
    CategoryIcon.car => LucideIcons.car,
    CategoryIcon.train => LucideIcons.train,
    CategoryIcon.plane => LucideIcons.plane,
    CategoryIcon.fuel => LucideIcons.fuel,
    CategoryIcon.wrench => LucideIcons.wrench,
    CategoryIcon.heartPulse => LucideIcons.heartPulse,
    CategoryIcon.zap => LucideIcons.zap,
    CategoryIcon.smartphone => LucideIcons.smartphone,
    CategoryIcon.receipt => LucideIcons.receipt,
    CategoryIcon.home => LucideIcons.house,
    CategoryIcon.shoppingBag => LucideIcons.shoppingBag,
    CategoryIcon.sparkles => LucideIcons.sparkles,
    CategoryIcon.film => LucideIcons.film,
    CategoryIcon.flame => LucideIcons.flame,
    CategoryIcon.bookOpen => LucideIcons.bookOpen,
    CategoryIcon.landmark => LucideIcons.landmark,
    CategoryIcon.gift => LucideIcons.gift,
    CategoryIcon.wine => LucideIcons.wine,
    CategoryIcon.pawPrint => LucideIcons.pawPrint,
    CategoryIcon.users => LucideIcons.users,
    CategoryIcon.income => LucideIcons.arrowDownLeft,
    CategoryIcon.tag => LucideIcons.tag,
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (background, foreground) = switch (visual.tone) {
      CategoryTone.amber => (AppColors.amber100, AppColors.amber800),
      CategoryTone.orange => (AppColors.orange100, AppColors.orange800),
      CategoryTone.emerald => (AppColors.emerald100, AppColors.emerald800),
      CategoryTone.sky => (AppColors.sky100, AppColors.sky800),
      CategoryTone.blue => (AppColors.blue100, AppColors.blue800),
      CategoryTone.stone => (AppColors.stone100, AppColors.stone800),
      CategoryTone.rose => (AppColors.rose100, AppColors.rose800),
      CategoryTone.cyan => (AppColors.cyan100, AppColors.cyan800),
      CategoryTone.violet => (AppColors.violet100, AppColors.violet800),
      CategoryTone.pink => (AppColors.pink100, AppColors.pink800),
      CategoryTone.teal => (AppColors.teal100, AppColors.teal800),
      CategoryTone.purple => (AppColors.purple100, AppColors.purple800),
      CategoryTone.indigo => (AppColors.indigo100, AppColors.indigo800),
      CategoryTone.yellow => (AppColors.yellow100, AppColors.yellow800),
      CategoryTone.fuchsia => (AppColors.fuchsia100, AppColors.fuchsia800),
      CategoryTone.mint => (
        colors.mint.withValues(alpha: AppSize.opacity_40),
        colors.mintDeep,
      ),
      CategoryTone.lavender => (
        colors.lavender.withValues(alpha: AppSize.opacity_40),
        colors.lavenderDeep,
      ),
      CategoryTone.neutral => (colors.surface, colors.textMuted),
    };
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: background, shape: BoxShape.circle),
        child: Icon(
          iconFor(visual.icon),
          size: AppSize.icon_18,
          color: foreground,
        ),
      ),
    );
  }
}
