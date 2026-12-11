import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';

/// `Chip.tsx` variants.
enum CommonChipVariant { positive, neutral, negative, info }

class CommonChip extends StatelessWidget {
  const CommonChip({
    super.key,
    required this.label,
    this.variant = CommonChipVariant.neutral,
    this.icon,
  });

  final String label;
  final CommonChipVariant variant;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (background, foreground) = switch (variant) {
      CommonChipVariant.positive => (colors.mint, colors.ink),
      CommonChipVariant.neutral => (colors.surface, colors.text),
      CommonChipVariant.negative => (colors.dangerSoft, colors.danger),
      CommonChipVariant.info => (colors.lavender, colors.ink),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppSize.radius_full),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSize.padding_12,
          vertical: AppSize.padding_4,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: AppSize.icon_10, color: foreground),
              const SizedBox(width: AppSize.space_4),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_12,
                  fontWeight: FontWeight.w500,
                  color: foreground,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
