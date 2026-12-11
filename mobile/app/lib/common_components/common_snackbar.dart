import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_durations.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';

/// Short floating message. Call from a `BlocListener`, never from `build`.
abstract final class CommonSnackbar {
  static void show(
    BuildContext context, {
    required String message,
    bool isError = false,
  }) {
    final colors = context.colors;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: AppDurations.snackbar,
          backgroundColor: isError ? colors.danger : colors.ink,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSize.radius_16),
          ),
          content: Text(
            message,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_13,
              fontWeight: FontWeight.w500,
              color: colors.textOnInk,
            ),
          ),
        ),
      );
  }
}
