import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_card.dart';
import 'package:flutter_app/common_components/common_illustration.dart';
import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/domain/money.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/utils/money_format.dart';

/// Chart colours from `palette.ts`.
abstract final class ChartPalette {
  static const List<Color> colors = [
    AppColors.chartSky,
    AppColors.chartLavender,
    AppColors.chartBlush,
    AppColors.chartMint,
    AppColors.chartButter,
    AppColors.chartPeach,
    AppColors.chartTeal,
    AppColors.chartLilac,
    AppColors.chartLime,
    AppColors.chartHoney,
  ];

  /// Default categories keep a fixed colour so "Food" looks the same on
  /// every chart.
  static const Map<String, Color> _known = {
    'Food': AppColors.chartSky,
    'Travel': AppColors.chartLavender,
    'Entertainment': AppColors.chartButter,
    'Utilities': AppColors.chartMint,
    'Other': AppColors.chartBlush,
    'Uncategorised': AppColors.chartUncategorised,
  };

  /// Other names take the next colour by position (`colorFor`).
  static const int _offset = 5;

  static Color forCategory(String name, int index) =>
      _known[name] ?? colors[(index + _offset) % colors.length];

  /// Previous period bars and group totals: fg at 22 %.
  static Color previous(BuildContext context) =>
      context.colors.fg.withValues(alpha: AppSize.opacity_22);

  static Color grid(BuildContext context) =>
      context.colors.fg.withValues(alpha: AppSize.opacity_10);
}

double _rupees(int minor) => minor / Money.paisePerRupee;

String _compact(double rupees) =>
    MoneyFormat.short((rupees * Money.paisePerRupee).round());

/// Rounds [max] up to a tidy axis end with about four steps.
({double max, double step}) _niceScale(double max) {
  if (max <= 0) {
    return (max: 1, step: 1);
  }
  final raw = max / AppSize.chartAxisTicks;
  final magnitude = math
      .pow(10, (math.log(raw) / math.ln10).floor())
      .toDouble();
  final residual = raw / magnitude;
  final niceResidual = residual <= 1
      ? 1
      : residual <= 2
      ? 2
      : residual <= 5
      ? 5
      : 10;
  final step = niceResidual * magnitude;
  return (max: (max / step).ceil() * step, step: step);
}

TextStyle _axisStyle(BuildContext context) => AppFontStyles.appFont(
  fontSize: AppSize.fontSize_11,
  color: context.colors.textMuted,
);

/// `ChartCard.tsx`: white card with a title, subtitle and an empty state
/// (illustration and message) in place of the chart.
class AnalyticsChartCard extends StatelessWidget {
  const AnalyticsChartCard({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.isEmpty = false,
    this.emptyArt,
    this.emptyText,
    this.semanticSummary,
  });

  final String title;
  final String? subtitle;
  final bool isEmpty;

  /// Illustration over the empty message, from [AppAssets].
  final String? emptyArt;
  final String? emptyText;
  final String? semanticSummary;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSize.padding_20),
      child: CommonCard(
        child: Semantics(
          container: true,
          label: semanticSummary == null ? title : '$title. $semanticSummary',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_15,
                  fontWeight: FontWeight.w500,
                  color: colors.text,
                ),
              ),
              if (subtitle case final subtitle?)
                Padding(
                  padding: const EdgeInsets.only(top: AppSize.padding_2),
                  child: Text(
                    subtitle,
                    style: AppFontStyles.appFont(
                      fontSize: AppSize.fontSize_12,
                      color: colors.textMuted,
                    ),
                  ),
                ),
              const SizedBox(height: AppSize.space_12),
              if (isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: emptyArt == null
                        ? AppSize.padding_40
                        : AppSize.padding_16,
                  ),
                  child: Column(
                    children: [
                      if (emptyArt case final art?) ...[
                        SizedBox(
                          height: AppSize.height_120,
                          child: CommonIllustration(
                            asset: art,
                            fallbackSize: AppSize.height_48,
                          ),
                        ),
                        const SizedBox(height: AppSize.space_12),
                      ],
                      Text(
                        emptyText ?? context.l10n.chartNothingYet,
                        textAlign: TextAlign.center,
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_13,
                          color: colors.textMuted,
                        ),
                      ),
                    ],
                  ),
                )
              else
                child,
            ],
          ),
        ),
      ),
    );
  }
}

/// `ChangeBadge.tsx`: ▲ 12% higher / ▼ 5% lower / No change, green when the
/// change is good news.
class ChangeBadge extends StatelessWidget {
  const ChangeBadge({
    super.key,
    required this.change,
    required this.previousLabel,
    this.higherIsBetter = false,
    this.isOnInk = false,
  });

  /// Null when there is nothing to compare with.
  final double? change;

  /// The month compared with ("Nov"), or null for "last month".
  final String? previousLabel;
  final bool higherIsBetter;

  /// Light tones for the ink card.
  final bool isOnInk;

  static const double _flatBand = 1;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final change = this.change;
    final neutral = isOnInk ? colors.textOnInkMuted : colors.textMuted;
    final base = AppFontStyles.appFont(
      fontSize: AppSize.fontSize_12,
      color: neutral,
    );
    final versus = previousLabel == null
        ? l10n.versusLastMonth
        : l10n.versusMonth(previousLabel ?? '');
    if (change == null) {
      return Text(
        previousLabel == null
            ? l10n.changeNewLastMonth
            : l10n.changeNewFor(previousLabel ?? ''),
        style: base,
      );
    }
    final isFlat = change.abs() < _flatBand;
    final isUp = change > 0;
    final color = isFlat
        ? neutral
        : isUp == higherIsBetter
        ? (isOnInk ? colors.mint : colors.mintDeep)
        : (isOnInk ? AppColors.dangerDark : colors.danger);
    final icon = isFlat
        ? LucideIcons.minus
        : isUp
        ? LucideIcons.arrowUpRight
        : LucideIcons.arrowDownRight;
    final percent = change.abs().toStringAsFixed(0);
    final text = isFlat
        ? '${l10n.changeNone} $versus'
        : '${isUp ? l10n.changeHigher(percent) : l10n.changeLower(percent)} '
              '$versus';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: AppSize.icon_14, color: color),
        const SizedBox(width: AppSize.space_4),
        Flexible(
          child: Text(text, style: base.copyWith(color: color)),
        ),
      ],
    );
  }
}

/// One entry of a chart legend.
typedef ChartSeries = ({String name, Color color});

/// Recharts legend: circle icons with the name in the series colour.
class ChartLegend extends StatelessWidget {
  const ChartLegend({super.key, required this.series});

  final List<ChartSeries> series;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSize.padding_8),
    child: Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSize.space_12,
      runSpacing: AppSize.space_4,
      children: [
        for (final item in series)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: AppSize.width_8,
                height: AppSize.width_8,
                decoration: BoxDecoration(
                  color: item.color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSize.space_8),
              Text(
                item.name,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_11,
                  color: context.colors.textMuted,
                ),
              ),
            ],
          ),
      ],
    ),
  );
}

/// `ChartTooltip.tsx`: a rounded card with a title and one row per series.
class ChartTooltipCard extends StatelessWidget {
  const ChartTooltipCard({super.key, required this.title, required this.rows});

  final String? title;
  final List<({String name, Color color, String value})> rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSize.padding_12,
        vertical: AppSize.padding_8,
      ),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppSize.radius_12),
        border: Border.all(
          color: colors.fg.withValues(alpha: AppSize.opacity_10),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title case final title?)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSize.padding_4),
              child: Text(
                title,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_12,
                  fontWeight: FontWeight.w500,
                  color: colors.text,
                ),
              ),
            ),
          for (final row in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSize.padding_2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: AppSize.width_10,
                    height: AppSize.width_10,
                    decoration: BoxDecoration(
                      color: row.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: AppSize.space_8),
                  Text(
                    row.name,
                    style: AppFontStyles.appFont(
                      fontSize: AppSize.fontSize_12,
                      color: colors.textMuted,
                    ),
                  ),
                  const SizedBox(width: AppSize.space_12),
                  Text(
                    row.value,
                    style: AppFontStyles.appFont(
                      fontSize: AppSize.fontSize_12,
                      fontWeight: FontWeight.w500,
                      color: colors.text,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// A slice of [CategoryDonut].
typedef DonutSlice = ({String name, int amountMinor, Color? color});

/// `CategoryDonut`: top six plus "Others", the total in the middle, and a
/// list with amount and share.
class CategoryDonut extends StatefulWidget {
  const CategoryDonut({
    super.key,
    required this.slices,
    required this.centerLabel,
  });

  final List<DonutSlice> slices;
  final String centerLabel;

  static const int _topCount = 6;

  @override
  State<CategoryDonut> createState() => _CategoryDonutState();
}

class _CategoryDonutState extends State<CategoryDonut> {
  int? _touched;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final total = widget.slices.fold<int>(0, (sum, s) => sum + s.amountMinor);
    final top = widget.slices.take(CategoryDonut._topCount).toList();
    final rest = widget.slices
        .skip(CategoryDonut._topCount)
        .fold<int>(0, (sum, s) => sum + s.amountMinor);
    final slices = <DonutSlice>[
      ...top,
      if (rest > 0)
        (
          name: l10n.chartOthers,
          amountMinor: rest,
          color: AppColors.chartUncategorised,
        ),
    ];
    Color colorOf(DonutSlice slice, int index) =>
        slice.color ?? ChartPalette.forCategory(slice.name, index);
    final touched = _touched;
    final touchedSlice = touched != null && touched < slices.length
        ? slices[touched]
        : null;
    return Column(
      children: [
        SizedBox(
          height: AppSize.height_200,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  centerSpaceRadius: AppSize.chartDonutHole,
                  sectionsSpace: AppSize.chartBarGap,
                  pieTouchData: PieTouchData(
                    touchCallback: (event, response) {
                      final index =
                          response?.touchedSection?.touchedSectionIndex;
                      if (!event.isInterestedForInteractions) {
                        setState(() => _touched = null);
                      } else if (index != null && index >= 0) {
                        setState(() => _touched = index);
                      }
                    },
                  ),
                  sections: [
                    for (final (index, slice) in slices.indexed)
                      PieChartSectionData(
                        value: _rupees(slice.amountMinor),
                        color: colorOf(slice, index),
                        radius: index == touched
                            ? AppSize.chartDonutRing + AppSize.space_4
                            : AppSize.chartDonutRing,
                        showTitle: false,
                      ),
                  ],
                ),
              ),
              IgnorePointer(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.centerLabel,
                      style: AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_12,
                        color: colors.textMuted,
                      ),
                    ),
                    Text(
                      MoneyFormat.short(total),
                      style:
                          AppFontStyles.appFont(
                            fontSize: AppSize.fontSize_22,
                            fontWeight: FontWeight.w500,
                            color: colors.text,
                          ).copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                    ),
                  ],
                ),
              ),
              if (touchedSlice != null && touched != null)
                Positioned(
                  top: 0,
                  right: 0,
                  child: IgnorePointer(
                    child: ChartTooltipCard(
                      title: null,
                      rows: [
                        (
                          name: touchedSlice.name,
                          color: colorOf(touchedSlice, touched),
                          value: MoneyFormat.rounded(touchedSlice.amountMinor),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSize.space_8),
        for (final (index, slice) in slices.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSize.padding_8),
            child: Row(
              children: [
                Container(
                  width: AppSize.width_8,
                  height: AppSize.width_8,
                  decoration: BoxDecoration(
                    color: colorOf(slice, index),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: AppSize.space_8),
                Expanded(
                  child: Text(
                    slice.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFontStyles.appFont(
                      fontSize: AppSize.fontSize_13,
                      color: colors.text,
                    ),
                  ),
                ),
                Text(
                  MoneyFormat.rounded(slice.amountMinor),
                  style:
                      AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_13,
                        fontWeight: FontWeight.w500,
                        color: colors.text,
                      ).copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                ),
                SizedBox(
                  width: AppSize.width_40,
                  child: Text(
                    '${total > 0 ? (slice.amountMinor * 100 / total).round() : 0}%',
                    textAlign: TextAlign.right,
                    style:
                        AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_13,
                          color: colors.textMuted,
                        ).copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// A row of [HorizontalBarChart]: two values drawn as thin bars.
typedef HorizontalBarRow = ({String name, int firstMinor, int secondMinor});

/// Recharts `layout="vertical"` bar chart with two series per row
/// (category compare, accounts, groups). Tap a row for its values.
class HorizontalBarChart extends StatefulWidget {
  const HorizontalBarChart({
    super.key,
    required this.rows,
    required this.first,
    required this.second,
    required this.labelWidth,
    required this.minHeight,
    required this.rowHeight,
  });

  final List<HorizontalBarRow> rows;
  final ChartSeries first;
  final ChartSeries second;
  final double labelWidth;
  final double minHeight;
  final double rowHeight;

  @override
  State<HorizontalBarChart> createState() => _HorizontalBarChartState();
}

class _HorizontalBarChartState extends State<HorizontalBarChart> {
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final axis = _axisStyle(context);
    var max = 0;
    for (final row in widget.rows) {
      max = math.max(max, math.max(row.firstMinor, row.secondMinor));
    }
    final scale = _niceScale(_rupees(max));
    final ticks = [
      for (var v = 0.0; v <= scale.max + scale.step / 2; v += scale.step) v,
    ];
    // Recharts sizes the whole chart, axis and legend included.
    final plotHeight = math.max(
      widget.minHeight - AppSize.height_56,
      widget.rows.length * widget.rowHeight,
    );
    final rowHeight = widget.rows.isEmpty
        ? widget.rowHeight
        : plotHeight / widget.rows.length;
    final selected = _selected;
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final plotWidth =
                constraints.maxWidth - widget.labelWidth - AppSize.space_12;
            double widthOf(int minor) =>
                plotWidth * (_rupees(minor) / scale.max).clamp(0, 1);
            return Stack(
              children: [
                Column(
                  children: [
                    SizedBox(
                      height: plotHeight,
                      child: Row(
                        children: [
                          SizedBox(
                            width: widget.labelWidth,
                            child: Column(
                              children: [
                                for (final row in widget.rows)
                                  SizedBox(
                                    height: rowHeight,
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: Padding(
                                        padding: const EdgeInsets.only(
                                          right: AppSize.padding_8,
                                        ),
                                        child: Text(
                                          row.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: axis,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: plotWidth,
                            child: Stack(
                              children: [
                                for (final tick in ticks)
                                  Positioned(
                                    left: plotWidth * tick / scale.max,
                                    top: 0,
                                    bottom: 0,
                                    child: Container(
                                      width: AppSize.border_1,
                                      color: ChartPalette.grid(context),
                                    ),
                                  ),
                                Column(
                                  children: [
                                    for (final (index, row)
                                        in widget.rows.indexed)
                                      GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onTap: () => setState(
                                          () => _selected = selected == index
                                              ? null
                                              : index,
                                        ),
                                        child: Container(
                                          height: rowHeight,
                                          color: selected == index
                                              ? colors.fg.withValues(
                                                  alpha: AppSize.opacity_6,
                                                )
                                              : AppColors.transparent,
                                          alignment: Alignment.centerLeft,
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              _HBar(
                                                width: widthOf(row.firstMinor),
                                                color: widget.first.color,
                                              ),
                                              const SizedBox(
                                                height: AppSize.chartBarGap,
                                              ),
                                              _HBar(
                                                width: widthOf(row.secondMinor),
                                                color: widget.second.color,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(
                        left: widget.labelWidth,
                        top: AppSize.padding_4,
                      ),
                      child: SizedBox(
                        height: AppSize.height_16,
                        width: plotWidth,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            for (final tick in ticks)
                              Positioned(
                                left: plotWidth * tick / scale.max,
                                child: FractionalTranslation(
                                  translation: Offset(
                                    tick == 0
                                        ? 0
                                        : tick >= scale.max
                                        ? -1
                                        : -0.5,
                                    0,
                                  ),
                                  child: Text(_compact(tick), style: axis),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                if (selected != null && selected < widget.rows.length)
                  Positioned(
                    right: 0,
                    top: (selected * rowHeight + rowHeight).clamp(
                      0,
                      math.max(0, plotHeight - rowHeight),
                    ),
                    child: IgnorePointer(
                      child: ChartTooltipCard(
                        title: widget.rows[selected].name,
                        rows: [
                          (
                            name: widget.first.name,
                            color: widget.first.color,
                            value: MoneyFormat.rounded(
                              widget.rows[selected].firstMinor,
                            ),
                          ),
                          (
                            name: widget.second.name,
                            color: widget.second.color,
                            value: MoneyFormat.rounded(
                              widget.rows[selected].secondMinor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        ChartLegend(series: [widget.first, widget.second]),
      ],
    );
  }
}

class _HBar extends StatelessWidget {
  const _HBar({required this.width, required this.color});

  final double width;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: AppSize.width_14,
    decoration: BoxDecoration(
      color: color,
      borderRadius: const BorderRadius.horizontal(
        right: Radius.circular(AppSize.chartBarRadius),
      ),
    ),
  );
}

/// A bar series of [ComboChart]. Series with the same [stack] key are
/// drawn on top of each other.
typedef ComboBars = ({
  String name,
  Color color,
  List<int> valuesMinor,
  bool stack,
  List<Color>? colors,
});

/// A line series of [ComboChart].
typedef ComboLine = ({
  String name,
  Color color,
  List<int> valuesMinor,
  bool showDots,
  bool rightAxis,
});

/// Recharts `ComposedChart`: vertical bars (grouped or stacked) with an
/// optional line, x labels, a compact y axis and a tap tooltip.
class ComboChart extends StatelessWidget {
  const ComboChart({
    super.key,
    required this.height,
    required this.labels,
    required this.bars,
    required this.maxBarWidth,
    this.line,
    this.tooltipTitle,
    this.labelEvery = 1,
    this.barRadius = AppSize.chartBarRadius,
    this.showLegend = true,
  });

  final double height;
  final List<String> labels;
  final List<ComboBars> bars;
  final ComboLine? line;
  final double maxBarWidth;
  final double barRadius;

  /// Show every n-th x label (long series such as days of the month).
  final int labelEvery;
  final String Function(int index)? tooltipTitle;
  final bool showLegend;

  static const double _bandFill = 0.8;

  @override
  Widget build(BuildContext context) {
    final count = labels.length;
    final axis = _axisStyle(context);
    final line = this.line;
    final isStacked = bars.isNotEmpty && bars.every((b) => b.stack);
    var barMax = 0.0;
    for (var i = 0; i < count; i++) {
      if (isStacked) {
        barMax = math.max(
          barMax,
          bars.fold(0.0, (sum, b) => sum + _rupees(b.valuesMinor[i])),
        );
      } else {
        for (final b in bars) {
          barMax = math.max(barMax, _rupees(b.valuesMinor[i]));
        }
      }
    }
    var lineMin = 0.0;
    var lineMax = 0.0;
    if (line != null) {
      for (final v in line.valuesMinor) {
        lineMax = math.max(lineMax, _rupees(v));
        lineMin = math.min(lineMin, _rupees(v));
      }
    }
    final sharedAxis = line == null || !line.rightAxis;
    final leftRaw = sharedAxis ? math.max(barMax, lineMax) : barMax;
    final leftScale = _niceScale(leftRaw);
    final leftMin = sharedAxis && lineMin < 0 ? -_niceScale(-lineMin).max : 0.0;
    final rightScale = _niceScale(lineMax);
    final grid = ChartPalette.grid(context);
    final rightReserved = sharedAxis ? 0.0 : AppSize.chartAxisWidth;

    FlTitlesData titles({
      required bool showLeft,
      required bool showRight,
      required bool showBottom,
    }) => FlTitlesData(
      topTitles: const AxisTitles(),
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: AppSize.chartAxisWidth,
          interval: leftScale.step,
          getTitlesWidget: (value, meta) => showLeft
              ? Text(_compact(value), style: axis)
              : const SizedBox.shrink(),
        ),
      ),
      rightTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: !sharedAxis,
          reservedSize: rightReserved,
          interval: rightScale.step,
          getTitlesWidget: (value, meta) => showRight
              ? Padding(
                  padding: const EdgeInsets.only(left: AppSize.padding_4),
                  child: Text(_compact(value), style: axis),
                )
              : const SizedBox.shrink(),
        ),
      ),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: AppSize.height_24,
          interval: 1,
          getTitlesWidget: (value, meta) {
            final index = value.round();
            final visible =
                showBottom &&
                index >= 0 &&
                index < count &&
                (index % labelEvery == 0 || index == count - 1) &&
                (value - index).abs() < AppSize.opacity_10;
            return visible
                ? Padding(
                    padding: const EdgeInsets.only(top: AppSize.padding_8),
                    child: Text(labels[index], style: axis),
                  )
                : const SizedBox.shrink();
          },
        ),
      ),
    );

    String tooltipText(int index) {
      final buffer = StringBuffer(tooltipTitle?.call(index) ?? labels[index]);
      for (final b in bars) {
        buffer.write(
          '\n● ${b.name}  ${MoneyFormat.rounded(b.valuesMinor[index])}',
        );
      }
      if (line != null) {
        buffer.write(
          '\n● ${line.name}  ${MoneyFormat.rounded(line.valuesMinor[index])}',
        );
      }
      return buffer.toString();
    }

    final colors = context.colors;
    return Column(
      children: [
        SizedBox(
          height: height,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final plotWidth =
                  constraints.maxWidth - AppSize.chartAxisWidth - rightReserved;
              final band = count == 0 ? 0.0 : plotWidth / count * _bandFill;
              final perBar = isStacked || bars.isEmpty
                  ? band
                  : band / bars.length;
              final barWidth = math.min(maxBarWidth, perBar);
              return Stack(
                children: [
                  BarChart(
                    BarChartData(
                      minY: leftMin,
                      maxY: leftScale.max,
                      alignment: BarChartAlignment.spaceAround,
                      groupsSpace: 0,
                      borderData: FlBorderData(show: false),
                      gridData: FlGridData(
                        drawVerticalLine: false,
                        horizontalInterval: leftScale.step,
                        getDrawingHorizontalLine: (value) =>
                            FlLine(color: grid, strokeWidth: AppSize.border_1),
                      ),
                      titlesData: titles(
                        showLeft: true,
                        showRight: false,
                        showBottom: true,
                      ),
                      barTouchData: BarTouchData(
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipColor: (group) => colors.card,
                          tooltipBorderRadius: BorderRadius.circular(
                            AppSize.radius_14,
                          ),
                          tooltipBorder: BorderSide(
                            color: colors.fg.withValues(
                              alpha: AppSize.opacity_10,
                            ),
                          ),
                          fitInsideHorizontally: true,
                          fitInsideVertically: true,
                          getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                              rodIndex == 0
                              ? BarTooltipItem(
                                  tooltipText(group.x),
                                  AppFontStyles.appFont(
                                    fontSize: AppSize.fontSize_12,
                                    fontWeight: FontWeight.w500,
                                    color: colors.text,
                                  ),
                                  textAlign: TextAlign.left,
                                )
                              : null,
                        ),
                      ),
                      barGroups: [
                        for (var i = 0; i < count; i++)
                          BarChartGroupData(
                            x: i,
                            barsSpace: AppSize.chartBarGap,
                            barRods: isStacked
                                ? [_stackedRod(i, barWidth)]
                                : [
                                    for (final b in bars)
                                      BarChartRodData(
                                        toY: _rupees(b.valuesMinor[i]),
                                        color: b.colors?[i] ?? b.color,
                                        width: barWidth,
                                        borderRadius: BorderRadius.vertical(
                                          top: Radius.circular(barRadius),
                                        ),
                                      ),
                                  ],
                          ),
                      ],
                    ),
                  ),
                  if (line != null)
                    IgnorePointer(
                      child: LineChart(
                        LineChartData(
                          minX: -0.5,
                          maxX: count - 0.5,
                          minY: sharedAxis ? leftMin : 0,
                          maxY: sharedAxis ? leftScale.max : rightScale.max,
                          borderData: FlBorderData(show: false),
                          gridData: const FlGridData(show: false),
                          lineTouchData: const LineTouchData(enabled: false),
                          titlesData: titles(
                            showLeft: false,
                            showRight: true,
                            showBottom: false,
                          ),
                          lineBarsData: [
                            LineChartBarData(
                              spots: [
                                for (final (i, v) in line.valuesMinor.indexed)
                                  FlSpot(i.toDouble(), _rupees(v)),
                              ],
                              isCurved: true,
                              preventCurveOverShooting: true,
                              color: line.color,
                              barWidth: AppSize.border_2,
                              dotData: FlDotData(
                                show: line.showDots,
                                getDotPainter: (spot, percent, bar, index) =>
                                    FlDotCirclePainter(
                                      radius: AppSize.chartDotRadius,
                                      color: colors.card,
                                      strokeColor: line.color,
                                      strokeWidth: AppSize.border_1,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        if (showLegend)
          ChartLegend(
            series: [
              for (final b in bars) (name: b.name, color: b.color),
              if (line != null) (name: line.name, color: line.color),
            ],
          ),
      ],
    );
  }

  BarChartRodData _stackedRod(int index, double width) {
    var from = 0.0;
    final items = <BarChartRodStackItem>[];
    for (final b in bars) {
      final to = from + _rupees(b.valuesMinor[index]);
      items.add(BarChartRodStackItem(from, to, b.color));
      from = to;
    }
    return BarChartRodData(
      toY: from,
      width: width,
      rodStackItems: items,
      borderRadius: BorderRadius.vertical(top: Radius.circular(barRadius)),
    );
  }
}

/// A day of [BudgetBurnChart]; [actualMinor] is null for days to come.
typedef BurnDay = ({String label, int idealMinor, int? actualMinor});

/// `BudgetBurnChart`: dashed even pace, shaded "you spent" line and the
/// limit as a dashed red line.
class BudgetBurnChart extends StatelessWidget {
  const BudgetBurnChart({
    super.key,
    required this.days,
    required this.limitMinor,
  });

  final List<BurnDay> days;
  final int limitMinor;

  static const int _labelCount = 5;
  static const double _headroom = 1.05;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final axis = _axisStyle(context);
    var max = _rupees(limitMinor);
    for (final day in days) {
      max = math.max(max, _rupees(day.actualMinor ?? 0));
      max = math.max(max, _rupees(day.idealMinor));
    }
    final scale = _niceScale(max * _headroom);
    final every = math.max(1, (days.length / _labelCount).ceil());
    final ideal = (name: l10n.chartEvenPace, color: AppColors.chartIdeal);
    final actual = (name: l10n.chartYouSpent, color: AppColors.chartSavings);
    return Column(
      children: [
        SizedBox(
          height: AppSize.height_240 - AppSize.height_24,
          child: LineChart(
            LineChartData(
              minY: 0,
              maxY: scale.max,
              minX: 0,
              maxX: math.max(1, days.length - 1).toDouble(),
              borderData: FlBorderData(show: false),
              gridData: FlGridData(
                drawVerticalLine: false,
                horizontalInterval: scale.step,
                getDrawingHorizontalLine: (value) => FlLine(
                  color: ChartPalette.grid(context),
                  strokeWidth: AppSize.border_1,
                ),
              ),
              extraLinesData: ExtraLinesData(
                horizontalLines: [
                  HorizontalLine(
                    y: _rupees(limitMinor),
                    color: AppColors.chartOver,
                    strokeWidth: AppSize.border_1,
                    dashArray: AppSize.chartReferenceDash,
                    label: HorizontalLineLabel(
                      show: true,
                      alignment: Alignment.topLeft,
                      style: AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_10,
                        color: AppColors.chartOver,
                      ),
                      labelResolver: (line) => l10n.chartLimit,
                    ),
                  ),
                ],
              ),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: AppSize.chartAxisWidth,
                    interval: scale.step,
                    getTitlesWidget: (value, meta) =>
                        Text(_compact(value), style: axis),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: AppSize.height_24,
                    interval: 1,
                    getTitlesWidget: (value, meta) {
                      final index = value.round();
                      final visible =
                          index >= 0 &&
                          index < days.length &&
                          (index % every == 0 || index == days.length - 1);
                      return visible
                          ? Padding(
                              padding: const EdgeInsets.only(
                                top: AppSize.padding_8,
                              ),
                              child: Text(days[index].label, style: axis),
                            )
                          : const SizedBox.shrink();
                    },
                  ),
                ),
              ),
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  getTooltipColor: (spot) => colors.card,
                  tooltipBorderRadius: BorderRadius.circular(AppSize.radius_14),
                  fitInsideHorizontally: true,
                  fitInsideVertically: true,
                  getTooltipItems: (spots) => [
                    for (final (i, spot) in spots.indexed)
                      i == 0
                          ? LineTooltipItem(
                              _tooltip(spot.x.round(), ideal, actual),
                              AppFontStyles.appFont(
                                fontSize: AppSize.fontSize_12,
                                fontWeight: FontWeight.w500,
                                color: colors.text,
                              ),
                              textAlign: TextAlign.left,
                            )
                          : null,
                  ],
                ),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: [
                    for (final (i, day) in days.indexed)
                      FlSpot(i.toDouble(), _rupees(day.idealMinor)),
                  ],
                  color: ideal.color,
                  barWidth: AppSize.border_2,
                  dashArray: AppSize.chartDash,
                  dotData: const FlDotData(show: false),
                ),
                LineChartBarData(
                  spots: [
                    for (final (i, day) in days.indexed)
                      if (day.actualMinor case final value?)
                        FlSpot(i.toDouble(), _rupees(value)),
                  ],
                  isCurved: true,
                  preventCurveOverShooting: true,
                  color: actual.color,
                  barWidth: AppSize.chartLineThick,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        actual.color.withValues(alpha: AppSize.opacity_15),
                        actual.color.withValues(alpha: AppSize.opacity_3),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        ChartLegend(series: [ideal, actual]),
      ],
    );
  }

  String _tooltip(int index, ChartSeries ideal, ChartSeries actual) {
    if (index < 0 || index >= days.length) {
      return '';
    }
    final day = days[index];
    final buffer = StringBuffer(day.label)
      ..write('\n● ${ideal.name}  ${MoneyFormat.rounded(day.idealMinor)}');
    if (day.actualMinor case final value?) {
      buffer.write('\n● ${actual.name}  ${MoneyFormat.rounded(value)}');
    }
    return buffer.toString();
  }
}
