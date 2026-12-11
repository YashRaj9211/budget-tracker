import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';

/// Inline error box (`bg-danger-soft text-danger`), announced to screen
/// readers when it appears.
class CommonErrorBanner extends StatelessWidget {
  const CommonErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.dangerSoft,
          borderRadius: BorderRadius.circular(AppSize.radius_16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSize.padding_12),
          child: Row(
            children: [
              Icon(
                LucideIcons.circleAlert,
                size: AppSize.icon_16,
                color: colors.danger,
              ),
              const SizedBox(width: AppSize.space_8),
              Expanded(
                child: Text(
                  message,
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_12,
                    fontWeight: FontWeight.w500,
                    color: colors.danger,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
