import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';

/// A pill that can be switched on: a check mark replaces its icon.
class OnboardingTogglePill extends StatelessWidget {
  const OnboardingTogglePill({
    super.key,
    required this.label,
    required this.isOn,
    required this.icon,
    required this.onTap,
    this.detail,
  });

  final String label;

  /// Quieter text after the label, for example a price.
  final String? detail;
  final bool isOn;

  /// Shown while off.
  final Widget icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final detail = this.detail;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = !isOn
        ? colors.surface
        : (isDark ? AppColors.white100 : colors.ink);
    final foreground = !isOn
        ? colors.text
        : (isDark ? AppColors.textOnAccent : colors.textOnInk);
    return Semantics(
      button: true,
      toggled: isOn,
      label: detail == null ? label : '$label $detail',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: background,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSize.padding_6,
              AppSize.padding_6,
              AppSize.padding_14,
              AppSize.padding_6,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox.square(
                  dimension: AppSize.width_28,
                  child: isOn
                      ? const DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.mint100,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            LucideIcons.check,
                            size: AppSize.icon_15,
                            color: AppColors.textOnAccent,
                          ),
                        )
                      : icon,
                ),
                const SizedBox(width: AppSize.space_6),
                Text(
                  label,
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_14,
                    color: foreground,
                  ),
                ),
                if (detail != null) ...[
                  const SizedBox(width: AppSize.space_6),
                  Text(
                    detail,
                    style: AppFontStyles.appFont(
                      fontSize: AppSize.fontSize_14,
                      color: foreground.withValues(alpha: AppSize.opacity_70),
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
