import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/utils/money_format.dart';
import 'package:flutter_app/features/onboarding/domain/starter_budget.dart';

/// Thick slider over the budget stops, with a coin-like thumb.
class StarterAmountSlider extends StatelessWidget {
  const StarterAmountSlider({
    super.key,
    required this.amountMinor,
    required this.onChanged,
  });

  final int amountMinor;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final last = StarterBudget.stopsMinor.length - 1;
    return SliderTheme(
      data: SliderThemeData(
        trackHeight: AppSize.sliderTrack,
        activeTrackColor: colors.lavender,
        inactiveTrackColor: colors.surface,
        activeTickMarkColor: AppColors.transparent,
        inactiveTickMarkColor: AppColors.transparent,
        overlayColor: colors.lavender.withValues(alpha: AppSize.opacity_20),
        trackShape: const RoundedRectSliderTrackShape(),
        thumbShape: _RingThumb(ring: colors.fg, fill: colors.card),
        showValueIndicator: ShowValueIndicator.never,
        padding: const EdgeInsets.symmetric(horizontal: AppSize.padding_4),
      ),
      child: Slider(
        value: StarterBudget.nearestStop(amountMinor).toDouble(),
        max: last.toDouble(),
        divisions: last,
        semanticFormatterCallback: (value) =>
            MoneyFormat.rounded(StarterBudget.stopsMinor[value.round()]),
        onChanged: (value) =>
            onChanged(StarterBudget.stopsMinor[value.round()]),
      ),
    );
  }
}

class _RingThumb extends SliderComponentShape {
  const _RingThumb({required this.ring, required this.fill});

  final Color ring;
  final Color fill;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      const Size.fromRadius(AppSize.sliderThumb);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    context.canvas
      ..drawCircle(center, AppSize.sliderThumb, Paint()..color = ring)
      ..drawCircle(
        center,
        AppSize.sliderThumb - AppSize.sliderThumbBorder,
        Paint()..color = fill,
      );
  }
}
