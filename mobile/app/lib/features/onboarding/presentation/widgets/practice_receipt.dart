import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_durations.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/utils/money_format.dart';
import 'package:flutter_app/features/onboarding/domain/entities/onboarding_practice.dart';
import 'package:flutter_app/features/onboarding/presentation/widgets/practice_labels.dart';

/// White paper with a torn top edge: what is left for today, then the
/// practice purchases, newest first.
class PracticeReceipt extends StatelessWidget {
  const PracticeReceipt({
    super.key,
    required this.leftTodayMinor,
    required this.purchases,
    required this.lineHeight,
    required this.headHeight,
  });

  final int leftTodayMinor;
  final List<PracticePurchase> purchases;
  final double lineHeight;
  final double headHeight;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isOver = leftTodayMinor < 0;
    return ClipPath(
      clipper: const _TornEdgeClipper(),
      child: ColoredBox(
        color: AppColors.white100,
        child: ListView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSize.padding_20,
            AppSize.padding_20,
            AppSize.padding_20,
            0,
          ),
          children: [
            SizedBox(
              height: headHeight - AppSize.padding_20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isOver ? l10n.introOverToday : l10n.introLeftToday,
                    maxLines: 1,
                    style: AppFontStyles.appFont(
                      fontSize: AppSize.fontSize_13,
                      color: AppColors.textOnAccentMuted,
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      MoneyFormat.rounded(leftTodayMinor.abs()),
                      style: AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_32,
                        fontWeight: FontWeight.w500,
                        color: isOver
                            ? AppColors.dangerLight
                            : AppColors.textOnAccent,
                        height: AppSize.lineHeight_tight,
                        tracking: AppSize.tracking_tight,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            for (final purchase in purchases.reversed)
              _Line(
                key: ValueKey(purchase),
                purchase: purchase,
                height: lineHeight,
              ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({super.key, required this.purchase, required this.height});

  final PracticePurchase purchase;
  final double height;

  @override
  Widget build(BuildContext context) {
    final style = AppFontStyles.appFont(
      fontSize: AppSize.fontSize_14,
      color: AppColors.textOnAccent,
    );
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppDurations.normal,
      builder: (context, opacity, child) =>
          Opacity(opacity: opacity, child: child),
      child: SizedBox(
        height: height,
        child: Row(
          children: [
            Text(purchase.label(context.l10n), style: style),
            const SizedBox(width: AppSize.space_8),
            Expanded(
              child: Text(
                purchase.category,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_12,
                  color: AppColors.textOnAccentMuted,
                ),
              ),
            ),
            Text(MoneyFormat.rounded(purchase.priceMinor), style: style),
          ],
        ),
      ),
    );
  }
}

class _TornEdgeClipper extends CustomClipper<Path> {
  const _TornEdgeClipper();

  static const double _toothWidth = 14;
  static const double _toothHeight = 7;

  @override
  Path getClip(Size size) {
    final path = Path()..moveTo(0, _toothHeight);
    final teeth = (size.width / _toothWidth).round();
    final width = size.width / teeth;
    for (var i = 0; i < teeth; i++) {
      path
        ..lineTo((i + 0.5) * width, 0)
        ..lineTo((i + 1) * width, _toothHeight);
    }
    return path
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(_TornEdgeClipper oldClipper) => false;
}
