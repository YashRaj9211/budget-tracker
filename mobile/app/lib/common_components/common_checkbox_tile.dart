import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';

/// A rounded row with a checkbox; the whole row toggles it.
class CommonCheckboxTile extends StatelessWidget {
  const CommonCheckboxTile({
    super.key,
    required this.label,
    required this.isOn,
    required this.onTap,
    this.description,
    this.background,
  });

  final String label;
  final String? description;
  final bool isOn;
  final VoidCallback onTap;

  /// The surface colour by default.
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final detail = description;
    return MergeSemantics(
      child: Material(
        color: background ?? colors.surface,
        borderRadius: BorderRadius.circular(AppSize.radius_20),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSize.radius_20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSize.padding_16,
              vertical: AppSize.padding_12,
            ),
            child: Row(
              children: [
                SizedBox.square(
                  dimension: AppSize.icon_20,
                  child: Checkbox(
                    value: isOn,
                    activeColor: colors.ink,
                    checkColor: colors.textOnInk,
                    side: BorderSide(color: colors.textMuted),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSize.radius_6),
                    ),
                    onChanged: (_) => onTap(),
                  ),
                ),
                const SizedBox(width: AppSize.space_12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_14,
                          fontWeight: FontWeight.w500,
                          color: colors.text,
                        ),
                      ),
                      if (detail != null)
                        Text(
                          detail,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppFontStyles.appFont(
                            fontSize: AppSize.fontSize_12,
                            color: colors.textMuted,
                          ),
                        ),
                    ],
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
