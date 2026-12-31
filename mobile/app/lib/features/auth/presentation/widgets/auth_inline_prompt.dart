import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/features/auth/presentation/widgets/auth_text_action.dart';

/// Muted words followed by an action, such as "New here? Create an account".
class AuthInlinePrompt extends StatelessWidget {
  const AuthInlinePrompt({
    super.key,
    required this.text,
    required this.actionLabel,
    required this.onTap,
    this.alignment = WrapAlignment.center,
  });

  final String text;
  final String actionLabel;

  /// Null shows the action disabled.
  final VoidCallback? onTap;
  final WrapAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Wrap(
      alignment: alignment,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          text,
          style: AppFontStyles.appFont(
            fontSize: AppSize.fontSize_14,
            color: colors.textMuted,
          ),
        ),
        AuthTextAction(
          label: actionLabel,
          color: onTap == null ? colors.textMuted : colors.text,
          fontSize: AppSize.fontSize_14,
          onTap: onTap,
        ),
      ],
    );
  }
}
