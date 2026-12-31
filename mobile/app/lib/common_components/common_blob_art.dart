import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_assets.dart';
import 'package:flutter_app/core/constants/app_colors.dart';

/// One blank eye: the white as fractions of the image, and the clay colour
/// left and right of it (sampled from the image) for when it is shut.
typedef BlobEye = ({Rect white, Color left, Color right});

/// The clay characters of the intro and the sign-in pages.
///
/// The images have blank eyes: pupils and eyelids are drawn on top so they
/// can move.
/// When an image is replaced, only its line here changes.
enum BlobArt {
  you(
    asset: AppAssets.onboardingYou,
    aspect: 803 / 640,
    eyes: [
      (
        white: Rect.fromLTWH(0.2160, 0.2257, 0.2253, 0.2538),
        left: AppColors.clayYouLeftFrom,
        right: AppColors.clayYouLeftTo,
      ),
      (
        white: Rect.fromLTWH(0.5398, 0.2242, 0.229, 0.2545),
        left: AppColors.clayYouRightFrom,
        right: AppColors.clayYouRightTo,
      ),
    ],
    lidColor: AppColors.clayYouLid,
    creaseColor: AppColors.clayYouCrease,
  ),
  meera(
    asset: AppAssets.onboardingFriendGreen,
    aspect: 910 / 480,
    eyes: [
      (
        white: Rect.fromLTWH(0.3231, 0.1399, 0.1837, 0.1558),
        left: AppColors.clayMeeraLeftFrom,
        right: AppColors.clayMeeraLeftTo,
      ),
      (
        white: Rect.fromLTWH(0.5813, 0.1526, 0.1813, 0.157),
        left: AppColors.clayMeeraRightFrom,
        right: AppColors.clayMeeraRightTo,
      ),
    ],
    lidColor: AppColors.clayMeeraLid,
    creaseColor: AppColors.clayMeeraCrease,
  ),
  kabir(
    asset: AppAssets.onboardingFriendLavender,
    aspect: 630 / 640,
    eyes: [
      (
        white: Rect.fromLTWH(0.2709, 0.2302, 0.1783, 0.248),
        left: AppColors.clayKabirLeftFrom,
        right: AppColors.clayKabirLeftTo,
      ),
      (
        white: Rect.fromLTWH(0.5424, 0.2283, 0.1805, 0.249),
        left: AppColors.clayKabirRightFrom,
        right: AppColors.clayKabirRightTo,
      ),
    ],
    lidColor: AppColors.clayKabirLid,
    creaseColor: AppColors.clayKabirCrease,
  ),

  /// Asleep, so there are no eyes to draw.
  zoya(
    asset: AppAssets.onboardingFriendCream,
    aspect: 662 / 520,
    eyes: [],
    lidColor: AppColors.clayZoyaLid,
    creaseColor: AppColors.clayZoyaCrease,
  ),

  /// "You" on the sign-up stage: holding the member card, and popping out of
  /// the envelope.
  holder(
    asset: AppAssets.onboardingHolder,
    aspect: 751 / 640,
    eyes: [
      (
        white: Rect.fromLTWH(0.2370, 0.2257, 0.2106, 0.2538),
        left: AppColors.clayHolderLeftFrom,
        right: AppColors.clayHolderLeftTo,
      ),
      (
        white: Rect.fromLTWH(0.5397, 0.2242, 0.214, 0.2545),
        left: AppColors.clayHolderRightFrom,
        right: AppColors.clayHolderRightTo,
      ),
    ],
    lidColor: AppColors.clayHolderLid,
    creaseColor: AppColors.clayHolderCrease,
  ),
  mail(
    asset: AppAssets.onboardingMail,
    aspect: 752 / 640,
    eyes: [
      (
        white: Rect.fromLTWH(0.3485, 0.2977, 0.1229, 0.1475),
        left: AppColors.clayMailLeftFrom,
        right: AppColors.clayMailLeftTo,
      ),
      (
        white: Rect.fromLTWH(0.5235, 0.2967, 0.1254, 0.1475),
        left: AppColors.clayMailRightFrom,
        right: AppColors.clayMailRightTo,
      ),
    ],
    lidColor: AppColors.clayMailLid,
    creaseColor: AppColors.clayMailCrease,
  );

  const BlobArt({
    required this.asset,
    required this.aspect,
    required this.eyes,
    required this.lidColor,
    required this.creaseColor,
  });

  final String asset;

  /// Image height divided by width.
  final double aspect;
  final List<BlobEye> eyes;

  /// Eyelid of a blink, and the crease of a shut eye.
  final Color lidColor;
  final Color creaseColor;

  /// The characters of the intro.
  static const List<BlobArt> cast = [you, meera, kabir, zoya];
}
