import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';

/// `Select variant="card"`: a white pill that opens a list.
class PillSelect extends StatelessWidget {
  const PillSelect({
    super.key,
    required this.value,
    required this.placeholder,
    required this.options,
    required this.onChanged,
    this.backgroundColor,
  });

  final String? value;
  final String placeholder;
  final List<(String, String)> options;
  final ValueChanged<String> onChanged;

  /// Card by default; `variant="surface"` passes the surface color.
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = AppFontStyles.appFont(
      fontSize: AppSize.fontSize_14,
      fontWeight: FontWeight.w500,
      color: colors.text,
    );
    return Container(
      height: AppSize.height_44,
      padding: const EdgeInsets.symmetric(horizontal: AppSize.padding_16),
      decoration: BoxDecoration(
        color: backgroundColor ?? colors.card,
        borderRadius: BorderRadius.circular(AppSize.radius_full),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: options.any((option) => option.$1 == value) ? value : null,
          hint: Text(
            placeholder,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_14,
              color: colors.textMuted,
            ),
          ),
          icon: Icon(
            LucideIcons.chevronDown,
            size: AppSize.icon_16,
            color: colors.textMuted,
          ),
          dropdownColor: colors.card,
          borderRadius: BorderRadius.circular(AppSize.radius_16),
          style: style,
          items: [
            for (final (id, label) in options)
              DropdownMenuItem(
                value: id,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (id) {
            if (id != null) {
              onChanged(id);
            }
          },
        ),
      ),
    );
  }
}
