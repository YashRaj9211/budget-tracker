import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_hatch_pattern.dart';
import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';

/// `ProgressBar.tsx`: a 20 px hatched track with a solid fill. On ink cards
/// the fill is mint and the hatch white; elsewhere ink with an outline.
class CommonProgressBar extends StatelessWidget {
  const CommonProgressBar({
    super.key,
    required this.percent,
    this.isOnInk = false,
    this.fillColor,
    this.height = AppSize.height_20,
  });

  /// 0–100; clamped.
  final double percent;
  final bool isOnInk;
  final Color? fillColor;
  final double height;

  static const double _full = 100;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fraction = (percent.clamp(0, _full)) / _full;
    final radius = BorderRadius.circular(AppSize.radius_full);
    return Semantics(
      value: '${percent.clamp(0, _full).round()}%',
      child: Container(
        height: height,
        decoration: BoxDecoration(
          borderRadius: radius,
          border: isOnInk ? null : Border.all(color: colors.fg),
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Stack(
            children: [
              Positioned.fill(
                child: CommonHatchPattern(
                  opacity: 1,
                  color: isOnInk ? AppColors.hatchOnInk : null,
                ),
              ),
              FractionallySizedBox(
                widthFactor: fraction,
                heightFactor: 1,
                child: ColoredBox(
                  color: fillColor ?? (isOnInk ? colors.mint : colors.ink),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
