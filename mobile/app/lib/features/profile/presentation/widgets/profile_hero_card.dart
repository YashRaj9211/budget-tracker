import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_card.dart';
import 'package:flutter_app/common_components/common_chip.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/features/auth/domain/entities/user_entity.dart';

/// Ink card with initials, name, handle and the "Active session" chip.
class ProfileHeroCard extends StatelessWidget {
  const ProfileHeroCard({super.key, required this.user});

  final UserEntity user;

  static const int _maxInitials = 2;

  /// First letters of the first two words of the name, else the first two
  /// letters of the username (`Profile.tsx`).
  String get _initials {
    final words = user.name
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty);
    if (words.isNotEmpty) {
      return words
          .take(_maxInitials)
          .map((word) => word.substring(0, 1))
          .join()
          .toUpperCase();
    }
    final username = user.username;
    return (username.length > _maxInitials
            ? username.substring(0, _maxInitials)
            : username)
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final tag = user.tag;
    final displayName = user.name.trim().isEmpty ? user.username : user.name;
    return CommonCard(
      variant: CommonCardVariant.ink,
      child: Row(
        children: [
          ExcludeSemantics(
            child: Container(
              width: AppSize.height_56,
              height: AppSize.height_56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.mint,
                shape: BoxShape.circle,
              ),
              child: Text(
                _initials,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_20,
                  fontWeight: FontWeight.w500,
                  color: colors.ink,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSize.space_16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_15,
                    fontWeight: FontWeight.w500,
                    color: colors.textOnInk,
                  ),
                ),
                Text(
                  tag == null
                      ? l10n.userHandle(user.username)
                      : l10n.userHandleWithTag(user.username, tag),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_12,
                    color: colors.textOnInkMuted,
                  ),
                ),
                const SizedBox(height: AppSize.space_8),
                CommonChip(
                  label: l10n.activeSession,
                  variant: CommonChipVariant.positive,
                  icon: LucideIcons.circleCheck,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
