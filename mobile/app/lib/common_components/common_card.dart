import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';

/// `Card.tsx` fills.
enum CommonCardVariant { white, ink, mint, lavender, light }

/// Rounded card: radius 28 and padding 16, or radius 20 and padding 12 when
/// [isNested]. Tappable when [onTap] is set.
class CommonCard extends StatelessWidget {
  const CommonCard({
    super.key,
    required this.child,
    this.variant = CommonCardVariant.white,
    this.isNested = false,
    this.padding,
    this.onTap,
  });

  final Widget child;
  final CommonCardVariant variant;
  final bool isNested;

  /// Overrides the default padding.
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = switch (variant) {
      CommonCardVariant.white => colors.card,
      CommonCardVariant.ink => colors.ink,
      CommonCardVariant.mint => colors.mint,
      CommonCardVariant.lavender => colors.lavender,
      CommonCardVariant.light => colors.surface,
    };
    final radius = BorderRadius.circular(
      isNested ? AppSize.radius_20 : AppSize.radius_28,
    );
    final content = Padding(
      padding:
          padding ??
          EdgeInsets.all(isNested ? AppSize.padding_12 : AppSize.padding_16),
      child: child,
    );
    return Material(
      color: color,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? content
          : InkWell(onTap: onTap, borderRadius: radius, child: content),
    );
  }
}
