import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';

enum CommonIconButtonVariant { surface, outline, card }

/// `IconButton.tsx`: a 40 px round button inside a 48 px touch target.
class CommonIconButton extends StatelessWidget {
  const CommonIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    this.onTap,
    this.variant = CommonIconButtonVariant.surface,
    this.iconColor,
    this.size = AppSize.width_40,
    this.iconSize = AppSize.icon_20,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onTap;
  final CommonIconButtonVariant variant;
  final Color? iconColor;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final background = switch (variant) {
      CommonIconButtonVariant.surface => colors.surface,
      CommonIconButtonVariant.outline => AppColors.transparent,
      CommonIconButtonVariant.card => colors.card,
    };
    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: AppSize.height_48,
        child: Center(
          child: Material(
            color: background,
            shape: CircleBorder(
              side: variant == CommonIconButtonVariant.outline
                  ? BorderSide(
                      color: colors.fg.withValues(alpha: AppSize.opacity_40),
                    )
                  : BorderSide.none,
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: SizedBox.square(
                dimension: size,
                child: Icon(
                  icon,
                  size: iconSize,
                  color: iconColor ?? colors.text,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
