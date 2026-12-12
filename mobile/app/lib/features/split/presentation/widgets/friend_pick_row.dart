import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/domain/entities/person_ref.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';

/// A friend in the add-group / add-member lists: ink when picked, with a
/// round check on the right (`AddGroupModal.tsx`).
class FriendPickRow extends StatelessWidget {
  const FriendPickRow({
    super.key,
    required this.person,
    required this.isSelected,
    required this.onTap,
  });

  final PersonRef person;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final title = isSelected ? colors.textOnInk : colors.text;
    final subtitle = isSelected
        ? colors.textOnInk.withValues(alpha: AppSize.opacity_70)
        : colors.textMuted;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSize.padding_6),
      child: Material(
        color: isSelected ? colors.ink : colors.surface,
        borderRadius: BorderRadius.circular(AppSize.radius_16),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSize.radius_16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSize.padding_10),
            child: Row(
              children: [
                Container(
                  width: AppSize.width_32,
                  height: AppSize.height_32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? colors.textOnInk.withValues(alpha: AppSize.opacity_20)
                        : colors.card,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    person.initials.isEmpty
                        ? '?'
                        : person.initials.substring(0, 1),
                    style: AppFontStyles.appFont(
                      fontSize: AppSize.fontSize_12,
                      fontWeight: FontWeight.w500,
                      color: title,
                    ),
                  ),
                ),
                const SizedBox(width: AppSize.space_10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        person.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_12,
                          fontWeight: FontWeight.w500,
                          color: title,
                        ),
                      ),
                      Text(
                        '@${person.username}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_10,
                          color: subtitle,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: AppSize.width_20,
                  height: AppSize.height_20,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected ? colors.mint : colors.card,
                    shape: BoxShape.circle,
                  ),
                  child: isSelected
                      ? Icon(
                          LucideIcons.check,
                          size: AppSize.icon_12,
                          color: colors.fg,
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
