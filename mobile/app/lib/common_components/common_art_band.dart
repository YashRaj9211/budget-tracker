import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_illustration.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';

/// Soft mint strip with an illustration standing on its bottom edge.
class CommonArtBand extends StatelessWidget {
  const CommonArtBand({
    super.key,
    required this.asset,
    required this.height,
    this.alignment = Alignment.bottomCenter,
    this.radius = 0,
  });

  final String asset;
  final double height;
  final Alignment alignment;

  /// Zero inside a card, which already clips its corners.
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      height: height,
      padding: const EdgeInsets.fromLTRB(
        AppSize.padding_16,
        AppSize.padding_12,
        AppSize.padding_16,
        0,
      ),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          colors.mint.withValues(alpha: AppSize.opacity_30),
          colors.card,
        ),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: SizedBox.expand(
        child: CommonIllustration(
          asset: asset,
          fallbackSize: AppSize.height_48,
          alignment: alignment,
        ),
      ),
    );
  }
}
