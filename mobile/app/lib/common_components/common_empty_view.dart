import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';

/// Centered icon, title and optional message, with an optional action.
class CommonEmptyView extends StatelessWidget {
  const CommonEmptyView({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSize.padding_24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: AppSize.icon_24, color: colors.textMuted),
            const SizedBox(height: AppSize.space_12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_16,
                fontWeight: FontWeight.w500,
                color: colors.text,
              ),
            ),
            if (message case final text?) ...[
              const SizedBox(height: AppSize.space_4),
              Text(
                text,
                textAlign: TextAlign.center,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_12,
                  color: colors.textMuted,
                  height: AppSize.lineHeight_relaxed,
                ),
              ),
            ],
            if (action case final actionWidget?) ...[
              const SizedBox(height: AppSize.space_16),
              actionWidget,
            ],
          ],
        ),
      ),
    );
  }
}
