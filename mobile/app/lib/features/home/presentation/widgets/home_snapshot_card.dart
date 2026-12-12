import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_card.dart';
import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/domain/money.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/routing/app_router.dart';
import 'package:flutter_app/core/utils/date_format.dart';
import 'package:flutter_app/core/utils/money_format.dart';
import 'package:flutter_app/features/home/domain/entities/home_overview.dart';

/// `HomeSnapshot.tsx`: this month's spending at a glance.
class HomeSnapshotCard extends StatelessWidget {
  const HomeSnapshotCard({super.key, required this.snapshot});

  final HomeSnapshot snapshot;

  /// Legend entries under the category bar.
  static const int _legendCount = 3;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final change = snapshot.changePercent;
    final previous = AppDateFormat.monthShort(snapshot.previousMonth);
    final changeText = change == null
        ? l10n.versusMonth(previous)
        : change == 0
        ? l10n.sameAsMonth(previous)
        : change > 0
        ? l10n.higherVersusMonth(change.abs().toStringAsFixed(0), previous)
        : l10n.lowerVersusMonth(change.abs().toStringAsFixed(0), previous);
    final segmentColors = [colors.mint, colors.lavender];
    Color colorAt(int index) =>
        index < segmentColors.length ? segmentColors[index] : colors.textMuted;

    return CommonCard(
      variant: CommonCardVariant.light,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.spentThisMonth,
                      style: AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_12,
                        color: colors.textMuted,
                      ),
                    ),
                    const SizedBox(height: AppSize.space_4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        MoneyFormat.rounded(snapshot.spentMinor),
                        maxLines: 1,
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_26,
                          fontWeight: FontWeight.w500,
                          color: colors.text,
                        ).copyWith(fontFeatures: _tabular),
                      ),
                    ),
                    const SizedBox(height: AppSize.space_8),
                    Text(
                      changeText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_12,
                        color: change == null || change == 0
                            ? colors.textMuted
                            : change > 0
                            ? colors.danger
                            : colors.mintDeep,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSize.space_8),
              _AnalyticsLink(label: l10n.analyticsLink),
            ],
          ),
          const SizedBox(height: AppSize.space_16),
          Semantics(
            label: l10n.spentSoFarChart,
            child: ExcludeSemantics(child: _Sparkline(snapshot: snapshot)),
          ),
          const SizedBox(height: AppSize.space_16),
          Semantics(
            label: l10n.spendingByCategory,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppSize.radius_full),
              child: SizedBox(
                height: AppSize.height_12,
                child: ColoredBox(
                  color: colors.card,
                  child: Row(
                    children: [
                      for (final (index, category)
                          in snapshot.categories.indexed)
                        if ((category.sharePercent * _flexScale).round() > 0)
                          Expanded(
                            flex: (category.sharePercent * _flexScale).round(),
                            child: ColoredBox(color: colorAt(index)),
                          ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSize.space_12),
          Wrap(
            spacing: AppSize.space_16,
            runSpacing: AppSize.space_8,
            children: [
              for (final (index, category)
                  in snapshot.categories.take(_legendCount).indexed)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: AppSize.width_10,
                      height: AppSize.width_10,
                      decoration: BoxDecoration(
                        color: colorAt(index),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: AppSize.space_8),
                    Text(
                      l10n.categoryShare(
                        category.name,
                        category.sharePercent.toStringAsFixed(0),
                      ),
                      style: AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_12,
                        color: colors.textMuted,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// Turns a percentage into an integer flex with 0.1% precision.
  static const int _flexScale = 10;
}

class _AnalyticsLink extends StatelessWidget {
  const _AnalyticsLink({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(AppSize.radius_8);
    return InkWell(
      borderRadius: radius,
      onTap: () => context.goNamed(AppRouter.analyticsName),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSize.height_32),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSize.padding_4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_12,
                  fontWeight: FontWeight.w500,
                  color: colors.text,
                ),
              ),
              const SizedBox(width: AppSize.space_4),
              Icon(
                LucideIcons.arrowUpRight,
                size: AppSize.icon_14,
                color: colors.text,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// `SpendSparkline.tsx`: running total up to [HomeSnapshot.lastDay].
class _Sparkline extends StatelessWidget {
  const _Sparkline({required this.snapshot});

  final HomeSnapshot snapshot;

  /// Day ticks on the x axis.
  static const double _tickInterval = 7;

  /// `07, Sun` for the tooltip.
  String _dayLabel(int day) {
    final point = snapshot.daily.elementAtOrNull(day - 1);
    if (point == null) {
      return day.toString().padLeft(2, '0');
    }
    return '${day.toString().padLeft(2, '0')}, '
        '${AppDateFormat.dayName(point.date)}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spots = [
      for (final point in snapshot.daily)
        if (point.date.day <= snapshot.lastDay)
          FlSpot(
            point.date.day.toDouble(),
            point.runningMinor / Money.paisePerRupee,
          ),
    ];
    final lastDayOfMonth = snapshot.daily.length.toDouble();
    return SizedBox(
      height: AppSize.height_96,
      child: LineChart(
        LineChartData(
          minX: 1,
          maxX: lastDayOfMonth,
          minY: 0,
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            topTitles: const AxisTitles(),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: _tickInterval,
                reservedSize: AppSize.height_24,
                getTitlesWidget: (value, meta) {
                  final day = value.toInt();
                  // Skip the extra end-of-month tick: it collides with 28.
                  if (day != 1 && day % _tickInterval.toInt() != 0) {
                    return const SizedBox.shrink();
                  }
                  return SideTitleWidget(
                    meta: meta,
                    space: AppSize.space_8,
                    child: Text(
                      day.toString(),
                      style: AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_10,
                        color: colors.textMuted,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => colors.card,
              fitInsideHorizontally: true,
              fitInsideVertically: true,
              getTooltipItems: (spots) => [
                for (final spot in spots)
                  LineTooltipItem(
                    MoneyFormat.amount((spot.y * Money.paisePerRupee).round()),
                    AppFontStyles.appFont(
                      fontSize: AppSize.fontSize_14,
                      fontWeight: FontWeight.w500,
                      color: colors.text,
                    ),
                    children: [
                      TextSpan(
                        text: '\n${_dayLabel(spot.x.toInt())}',
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_10,
                          fontWeight: FontWeight.w400,
                          color: colors.textMuted.withValues(
                            alpha: AppSize.opacity_70,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              preventCurveOverShooting: true,
              color: AppColors.chartSavings,
              barWidth: AppSize.border_2,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.chartSavings.withValues(
                      alpha: AppSize.opacity_15,
                    ),
                    AppColors.chartSavings.withValues(alpha: AppSize.opacity_3),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const _tabular = [FontFeature.tabularFigures()];
