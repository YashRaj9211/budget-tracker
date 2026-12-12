import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_circular_progress_indicator.dart';
import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';

/// `Button.tsx` variants: primary (ink), surface, danger (filled) and
/// outline (1 px border).
enum CommonButtonVariant {
  primary,
  surface,
  accent,
  danger,
  outline,
  dangerOutline,
  dangerSoft,
}

/// Full-width pill button.
class CommonButton extends StatelessWidget {
  const CommonButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = CommonButtonVariant.primary,
    this.height = AppSize.height_48,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
    this.loadingLabel,
    this.isUppercase = false,
    this.hasShadow = false,
    this.labelFontSize = AppSize.fontSize_12,
  });

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final CommonButtonVariant variant;
  final double height;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final bool isLoading;

  /// Shown instead of [label] while [isLoading].
  final String? loadingLabel;

  /// Uppercase with wider tracking, as on the welcome screen.
  final bool isUppercase;
  final bool hasShadow;

  /// 12 px on the auth screens, 14 px for in-app buttons (`Button.tsx`).
  final double labelFontSize;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (background, foreground, borderColor) = switch (variant) {
      CommonButtonVariant.primary => (colors.ink, colors.textOnInk, null),
      CommonButtonVariant.surface => (colors.surface, colors.text, null),
      CommonButtonVariant.accent => (colors.mint, colors.fg, null),
      CommonButtonVariant.danger => (colors.danger, colors.textOnInk, null),
      CommonButtonVariant.dangerSoft => (
        colors.dangerSoft,
        colors.danger,
        null,
      ),
      CommonButtonVariant.outline => (
        AppColors.transparent,
        colors.fg,
        colors.fg,
      ),
      CommonButtonVariant.dangerOutline => (
        AppColors.transparent,
        colors.danger,
        colors.danger,
      ),
    };
    final isEnabled = onPressed != null && !isLoading;
    final shape = StadiumBorder(
      side: borderColor == null
          ? BorderSide.none
          : BorderSide(color: borderColor, width: AppSize.border_1),
    );
    final text = isLoading ? (loadingLabel ?? label) : label;
    final textStyle = isUppercase
        ? AppFontStyles.buttonCaps(foreground)
        : AppFontStyles.appFont(
            fontSize: labelFontSize,
            fontWeight: FontWeight.w500,
            color: foreground,
            tracking: AppSize.tracking_wide,
          );

    return Semantics(
      button: true,
      enabled: isEnabled,
      label: text,
      excludeSemantics: true,
      child: Opacity(
        opacity: isEnabled || isLoading ? 1 : AppSize.opacity_50,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            shape: shape,
            shadows: hasShadow
                ? const [
                    BoxShadow(
                      color: AppColors.shadowSoft,
                      blurRadius: AppSize.blur_6,
                      offset: Offset(0, AppSize.shadowOffset_4),
                    ),
                  ]
                : null,
          ),
          child: Material(
            color: background,
            shape: shape,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: isEnabled ? onPressed : null,
              customBorder: shape,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: height,
                  minWidth: double.infinity,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSize.padding_20,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (isLoading) ...[
                        CommonCircularProgressIndicator(
                          size: AppSize.icon_16,
                          color: foreground,
                        ),
                        const SizedBox(width: AppSize.space_8),
                      ] else if (leadingIcon != null) ...[
                        Icon(
                          leadingIcon,
                          size: AppSize.icon_16,
                          color: foreground,
                        ),
                        const SizedBox(width: AppSize.space_8),
                      ],
                      Flexible(
                        child: Text(
                          isUppercase ? text.toUpperCase() : text,
                          style: textStyle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (!isLoading && trailingIcon != null) ...[
                        const SizedBox(width: AppSize.space_8),
                        Icon(
                          trailingIcon,
                          size: AppSize.icon_16,
                          color: foreground,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
