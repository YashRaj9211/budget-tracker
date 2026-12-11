import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_button.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';

/// Shown when loading failed and there is nothing saved to show.
class CommonErrorView extends StatelessWidget {
  const CommonErrorView({
    super.key,
    required this.title,
    required this.message,
    this.onRetry,
  });

  final String title;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSize.padding_16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSize.radius_24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            LucideIcons.cloudOff,
            size: AppSize.icon_28,
            color: colors.danger,
          ),
          const SizedBox(height: AppSize.space_8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_14,
              fontWeight: FontWeight.w500,
              color: colors.danger,
            ),
          ),
          const SizedBox(height: AppSize.space_4),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_12,
              color: colors.textMuted,
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: AppSize.space_12),
            CommonButton(
              label: context.l10n.retry,
              onPressed: onRetry,
              height: AppSize.height_40,
              isUppercase: false,
            ),
          ],
        ],
      ),
    );
  }
}
