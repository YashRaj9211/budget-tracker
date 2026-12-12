import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_art_band.dart';
import 'package:flutter_app/common_components/common_illustration.dart';
import 'package:flutter_app/core/constants/app_assets.dart';
import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/features/auth/domain/entities/user_entity.dart';

/// Banner, then initials (or the mascot when there is no name) overlapping
/// it, with name and handle below.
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Stack(
          alignment: Alignment.topCenter,
          children: [
            const Padding(
              // The avatar hangs half below the banner.
              padding: EdgeInsets.only(bottom: AppSize.height_40),
              child: CommonArtBand(
                asset: AppAssets.profileBanner,
                height: AppSize.height_120,
                alignment: Alignment.bottomRight,
                radius: AppSize.radius_28,
              ),
            ),
            Positioned(
              left: AppSize.padding_16,
              bottom: 0,
              child: ExcludeSemantics(
                child: Container(
                  width: AppSize.height_80,
                  height: AppSize.height_80,
                  alignment: Alignment.center,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: colors.mint,
                    shape: BoxShape.circle,
                    // Page color ring, so the avatar stands off the banner.
                    border: Border.all(
                      color: colors.canvas,
                      width: AppSize.width_4,
                    ),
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
            ),
          ],
        ),
        const SizedBox(height: AppSize.space_8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSize.padding_16),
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
