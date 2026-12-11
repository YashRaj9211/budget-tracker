import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_icon_button.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';

/// Back button and centered title for pushed screens.
class CommonAppBar extends StatelessWidget {
  const CommonAppBar({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSize.padding_8),
      child: Row(
        children: [
          CommonIconButton(
            icon: LucideIcons.chevronLeft,
            semanticLabel: context.l10n.back,
            onTap: () => context.pop(),
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_16,
                fontWeight: FontWeight.w500,
                color: colors.text,
              ),
            ),
          ),
          SizedBox(width: AppSize.height_48, child: trailing),
        ],
      ),
    );
  }
}
