import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_illustration.dart';
import 'package:flutter_app/core/constants/app_assets.dart';
import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/features/auth/domain/entities/user_entity.dart';

/// Initials (or the mascot when there is no name), name and handle,
/// straight on the page.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.user});

  final UserEntity user;

  static const int _maxInitials = 2;

  /// First letters of the first two words of the name.
  String get _initials => user.name
      .trim()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .take(_maxInitials)
      .map((word) => word.substring(0, 1))
      .join()
      .toUpperCase();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final tag = user.tag;
    final hasName = user.name.trim().isNotEmpty;
    return Row(
      children: [
        ExcludeSemantics(
          child: Container(
            width: AppSize.height_72,
            height: AppSize.height_72,
            alignment: Alignment.center,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: colors.mint,
              shape: BoxShape.circle,
            ),
            child: !hasName
                ? const CommonIllustration(
                    asset: AppAssets.profileAvatarEmpty,
                    fallbackSize: AppSize.height_32,
                  )
                : Text(
                    _initials,
                    textScaler: TextScaler.noScaling,
                    style: AppFontStyles.appFont(
                      fontSize: AppSize.fontSize_26,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textOnAccent,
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
                hasName ? user.name : user.username,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_20,
                  fontWeight: FontWeight.w500,
                  color: colors.text,
                ),
              ),
              Text(
                tag == null
                    ? l10n.userHandle(user.username)
                    : l10n.userHandleWithTag(user.username, tag),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_14,
                  color: colors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
