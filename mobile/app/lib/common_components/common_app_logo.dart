import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_assets.dart';

/// The Dekh Kar logo. [isGrayscale] is used for the faint watermark.
class CommonAppLogo extends StatelessWidget {
  const CommonAppLogo({
    super.key,
    required this.size,
    this.semanticLabel,
    this.isGrayscale = false,
  });

  final double size;

  /// Null hides the logo from screen readers (decorative use).
  final String? semanticLabel;
  final bool isGrayscale;

  /// Luminance weights (ITU-R BT.709) for a grayscale filter.
  static const List<double> _grayscaleMatrix = [
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0, //
  ];

  @override
  Widget build(BuildContext context) {
    final logo = SvgPicture.asset(
      AppAssets.logo,
      width: size,
      height: size,
      semanticsLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
    if (!isGrayscale) {
      return logo;
    }
    return ColorFiltered(
      colorFilter: const ColorFilter.matrix(_grayscaleMatrix),
      child: logo,
    );
  }
}
