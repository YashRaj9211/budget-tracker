import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';

/// Round initials.
class CommonAvatar extends StatelessWidget {
  const CommonAvatar({
    super.key,
    required this.initials,
    this.size = AppSize.width_40,
    this.background,
    this.foreground,
  });

  final String initials;
  final double size;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background ?? colors.surface,
          shape: BoxShape.circle,
        ),
        child: Text(
          initials,
          maxLines: 1,
          style: AppFontStyles.appFont(
            fontSize: AppSize.fontSize_14,
            fontWeight: FontWeight.w500,
            color: foreground ?? colors.text,
          ),
        ),
      ),
    );
  }
}
