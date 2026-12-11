import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_card.dart';
import 'package:flutter_app/common_components/common_error_view.dart';
import 'package:flutter_app/common_components/common_progress_bar.dart';
import 'package:flutter_app/common_components/common_segmented_tabs.dart';
import 'package:flutter_app/common_components/common_skeleton.dart';
import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/domain/money.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/extensions/failure_message_extension.dart';
import 'package:flutter_app/core/utils/money_format.dart';
import 'package:flutter_app/features/analytics/domain/entities/history_entity.dart';
import 'package:flutter_app/features/analytics/presentation/bloc/history_bloc.dart';

/// History tab: server-side totals over 3, 6 or 12 months.
class HistoryTab extends StatefulWidget {
  const HistoryTab({super.key});

  @override
  State<HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<HistoryTab> {
  static const List<int> _ranges = [3, 6, 12];

  @override
  void initState() {
    super.initState();
    context.read<HistoryBloc>().add(const LoadHistory());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return BlocBuilder<HistoryBloc, HistoryState>(
      builder: (context, state) {
        final history = state.history;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CommonSegmentedTabs<int>(
              selected: state.months,
              tabs: [
                for (final range in _ranges) (range, l10n.historyMonths(range)),
              ],
              onChanged: (months) =>
                  context.read<HistoryBloc>().add(LoadHistory(months: months)),
            ),
            const SizedBox(height: AppSize.space_12),
            if (state.status == HistoryStatus.failure && history == null)
              CommonErrorView(
                title: l10n.couldNotLoadHistory,
                message: state.failure?.message(l10n) ?? l10n.errorUnexpected,
                onRetry: () =>
                    context.read<HistoryBloc>().add(const LoadHistory()),
              )
            else if (history == null)
              const CommonSkeleton(
                height: AppSize.height_200,
                radius: AppSize.radius_28,
              )
            else ...[
              CommonCard(
                variant: CommonCardVariant.light,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.historyTotalSpent,
                      style: AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_12,
                        color: colors.textMuted,
                      ),
                    ),
                    Text(
                      MoneyFormat.rounded(history.totalSpentMinor),
                      style: AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_26,
                        fontWeight: FontWeight.w500,
                        color: colors.text,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSize.space_12),
              _Section(
                title: l10n.historyMonthly,
                hint: l10n.historyMonthlyHint,
                child: _Monthly(history: history),
              ),
              _Section(
                title: l10n.historyByCategory,
                hint: l10n.historyByCategoryHint,
                child: history.categories.isEmpty
                    ? Text(l10n.chartNoData)
                    : _Categories(categories: history.categories),
              ),
              _Section(
                title: l10n.historyGroups,
                hint: l10n.historyGroupsHint,
                child: history.groups.isEmpty
                    ? Text(l10n.chartNoData)
                    : _Groups(groups: history.groups),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.hint,
    required this.child,
  });

  final String title;
  final String hint;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSize.padding_12),
      child: CommonCard(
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
            Text(
              hint,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_12,
                color: colors.textMuted,
              ),
            ),
            const SizedBox(height: AppSize.space_12),
            child,
          ],
        ),
      ),
    );
  }
}

class _Monthly extends StatelessWidget {
  const _Monthly({required this.history});

  final HistoryEntity history;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final axis = AppFontStyles.appFont(
      fontSize: AppSize.fontSize_10,
      color: colors.textMuted,
    );
    const noAxis = AxisTitles();
    double rupees(int minor) => minor / Money.paisePerRupee;
    return Column(
      children: [
        SizedBox(
          height: AppSize.height_200,
          child: BarChart(
            BarChartData(
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: AppSize.height_44,
                    getTitlesWidget: (value, meta) => Text(
                      MoneyFormat.short((value * Money.paisePerRupee).round()),
                      style: axis,
                    ),
                  ),
                ),
                rightTitles: noAxis,
                topTitles: noAxis,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) => Padding(
                      padding: const EdgeInsets.only(top: AppSize.padding_4),
                      child: Text(
                        history.trend[value.toInt()].label,
                        style: axis,
                      ),
                    ),
                  ),
                ),
              ),
              barGroups: [
                for (final (index, month) in history.trend.indexed)
                  BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: rupees(month.spentMinor),
                        width: AppSize.width_10,
                        rodStackItems: [
                          BarChartRodStackItem(
                            0,
                            rupees(month.personalMinor),
                            AppColors.chartSky,
                          ),
                          BarChartRodStackItem(
                            rupees(month.personalMinor),
                            rupees(month.spentMinor),
                            AppColors.chartLavender,
                          ),
                        ],
                      ),
                      BarChartRodData(
                        toY: rupees(month.lentMinor),
                        color: AppColors.chartMint,
                        width: AppSize.width_10,
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSize.space_8),
        Wrap(
          spacing: AppSize.space_16,
          children: [
            _Legend(color: AppColors.chartSky, label: l10n.legendPersonal),
            _Legend(color: AppColors.chartLavender, label: l10n.legendShared),
            _Legend(color: AppColors.chartMint, label: l10n.legendLent),
          ],
        ),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: AppSize.width_10,
        height: AppSize.width_10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: AppSize.space_6),
      Text(
        label,
        style: AppFontStyles.appFont(
          fontSize: AppSize.fontSize_12,
          color: context.colors.textMuted,
        ),
      ),
    ],
  );
}

class _Categories extends StatelessWidget {
  const _Categories({required this.categories});

  final List<HistoryCategory> categories;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final maxMinor = categories.fold(
      1,
      (max, category) =>
          category.amountMinor > max ? category.amountMinor : max,
    );
    return Column(
      children: [
        for (final category in categories)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSize.padding_12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        category.name,
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_13,
                          fontWeight: FontWeight.w500,
                          color: colors.text,
                        ),
                      ),
                    ),
                    Text(
                      MoneyFormat.rounded(category.amountMinor),
                      style: AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_12,
                        color: colors.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSize.space_4),
                CommonProgressBar(
                  percent: category.amountMinor * 100 / maxMinor,
                  fillColor: AppColors.chartSky,
                  height: AppSize.height_12,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Groups extends StatelessWidget {
  const _Groups({required this.groups});

  final List<HistoryGroup> groups;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return Column(
      children: [
        for (final group in groups)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSize.padding_12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        group.name,
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_13,
                          fontWeight: FontWeight.w500,
                          color: colors.text,
                        ),
                      ),
                    ),
                    Text(
                      l10n.historyShareOfTotal(
                        MoneyFormat.rounded(group.shareMinor),
                        MoneyFormat.rounded(group.totalMinor),
                      ),
                      style: AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_12,
                        color: colors.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSize.space_4),
                CommonProgressBar(
                  percent: group.totalMinor == 0
                      ? 0
                      : group.shareMinor * 100 / group.totalMinor,
                  fillColor: AppColors.chartLavender,
                  height: AppSize.height_12,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
