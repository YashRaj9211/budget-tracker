import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_button.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';

/// Asks before a destructive or irreversible action. Resolves to true only
/// when the user confirms.
abstract final class CommonConfirmationDialog {
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    bool isDestructive = true,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final colors = dialogContext.colors;
        return Dialog(
          backgroundColor: colors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSize.radius_28),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSize.padding_20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_17,
                    fontWeight: FontWeight.w500,
                    color: colors.text,
                  ),
                ),
                const SizedBox(height: AppSize.space_8),
                Text(
                  message,
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_13,
                    color: colors.textMuted,
                    height: AppSize.lineHeight_relaxed,
                  ),
                ),
                const SizedBox(height: AppSize.space_20),
                CommonButton(
                  label: confirmLabel,
                  variant: isDestructive
                      ? CommonButtonVariant.danger
                      : CommonButtonVariant.primary,
                  isUppercase: false,
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                ),
                const SizedBox(height: AppSize.space_8),
                CommonButton(
                  label: dialogContext.l10n.cancel,
                  variant: CommonButtonVariant.surface,
                  isUppercase: false,
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                ),
              ],
            ),
          ),
        );
      },
    );
    return confirmed ?? false;
  }
}
