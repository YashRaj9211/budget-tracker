import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';

/// Small icon + text link used around the auth forms ("Resend Code",
/// "Change email", "Sign in with password instead"). The tap area is at
/// least 48 px tall.
class AuthTextAction extends StatelessWidget {
  const AuthTextAction({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.onTap,
    this.fontSize = AppSize.fontSize_11,
    this.fontWeight = FontWeight.w500,
  });

  final String label;
  final Color color;
  final IconData? icon;

  /// Null shows the action disabled.
  final VoidCallback? onTap;
  final double fontSize;
  final FontWeight fontWeight;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSize.radius_12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSize.height_48,
            minWidth: AppSize.height_48,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSize.padding_4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: AppSize.icon_12, color: color),
                  const SizedBox(width: AppSize.space_4),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFontStyles.appFont(
                      fontSize: fontSize,
                      fontWeight: fontWeight,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
