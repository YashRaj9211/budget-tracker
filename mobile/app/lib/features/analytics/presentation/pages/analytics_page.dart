import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_button.dart';
import 'package:flutter_app/common_components/common_card.dart';
import 'package:flutter_app/common_components/common_month_switcher.dart';
import 'package:flutter_app/common_components/common_offline_banner.dart';
import 'package:flutter_app/common_components/common_progress_bar.dart';
import 'package:flutter_app/common_components/common_segmented_tabs.dart';
import 'package:flutter_app/common_components/common_skeleton.dart';
import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/domain/budget_math.dart';
import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/money.dart';
import 'package:flutter_app/core/domain/month_analytics.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/routing/app_router.dart';
import 'package:flutter_app/core/utils/date_format.dart';
import 'package:flutter_app/core/utils/money_format.dart';
import 'package:flutter_app/features/analytics/domain/entities/analytics_overview.dart';
import 'package:flutter_app/features/analytics/presentation/bloc/analytics_bloc.dart';
import 'package:flutter_app/features/analytics/presentation/bloc/analytics_event.dart';
import 'package:flutter_app/features/analytics/presentation/bloc/analytics_state.dart';
import 'package:flutter_app/features/analytics/presentation/widgets/history_tab.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_app/features/data_sync/presentation/bloc/data_sync_bloc.dart';
import 'package:flutter_app/features/data_sync/presentation/bloc/data_sync_state.dart';
import 'package:flutter_app/l10n/generated/app_localizations.dart';

/// Analytics tab: Overview, Trends, Budget and History.
class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  @override
  void initState() {
    super.initState();
    context.read<AnalyticsBloc>().add(
      WatchAnalytics(
        userId: context.read<AuthBloc>().state.user?.id ?? '',
        today: CalendarDate.today(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => const _AnalyticsView();
}

double _rupees(int minor) => minor / Money.paisePerRupee;

class _AnalyticsView extends StatelessWidget {
  const _AnalyticsView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<AnalyticsBloc>();
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSize.padding_16,
          AppSize.padding_16,
          AppSize.padding_16,
          AppSize.padding_128,
        ),
        children: [
          Text(
            l10n.analyticsTitle,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_20,
              fontWeight: FontWeight.w500,
              color: context.colors.text,
            ),
          ),
          const _OfflineBanner(),
          const SizedBox(height: AppSize.space_12),
          BlocBuilder<AnalyticsBloc, AnalyticsState>(
            buildWhen: (previous, current) => previous.tab != current.tab,
            builder: (context, state) => CommonSegmentedTabs<AnalyticsTab>(
              selected: state.tab,
              tabs: [
                (AnalyticsTab.overview, l10n.tabOverview),
                (AnalyticsTab.trends, l10n.tabTrends),
                (AnalyticsTab.budget, l10n.tabBudget),
                (AnalyticsTab.history, l10n.tabHistory),
              ],
              onChanged: (tab) => bloc.add(SelectAnalyticsTab(tab)),
            ),
          ),
          const SizedBox(height: AppSize.space_12),
          BlocBuilder<AnalyticsBloc, AnalyticsState>(
            buildWhen: (previous, current) =>
                previous.month != current.month || previous.tab != current.tab,
            builder: (context, state) =>
                state.tab == AnalyticsTab.budget ||
                    state.tab == AnalyticsTab.history
                ? const SizedBox.shrink()
                : CommonMonthSwitcher(
                    month: state.month,
                    onPrevious: () => bloc.add(const ChangeAnalyticsMonth(-1)),
                    onNext: () => bloc.add(const ChangeAnalyticsMonth(1)),
                  ),
          ),
          const SizedBox(height: AppSize.space_8),
          BlocBuilder<AnalyticsBloc, AnalyticsState>(
            builder: (context, state) {
              if (state.tab == AnalyticsTab.history) {
                return const HistoryTab();
              }
              final overview = state.overview;
              if (overview == null) {
                return const CommonSkeleton(
                  height: AppSize.height_200,
                  radius: AppSize.radius_28,
                );
              }
              return switch (state.tab) {
                AnalyticsTab.overview => _Overview(overview: overview),
                AnalyticsTab.trends => _Trends(overview: overview),
                AnalyticsTab.budget => _BudgetTab(overview: overview),
                AnalyticsTab.history => const HistoryTab(),
              };
            },
          ),
        ],
      ),
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DataSyncBloc, DataSyncState>(
      buildWhen: (previous, current) =>
          previous.isOffline != current.isOffline ||
          previous.pendingCount != current.pendingCount,
      builder: (context, sync) => Padding(
        padding: EdgeInsets.only(
          top: sync.isOffline || sync.pendingCount > 0 ? AppSize.padding_8 : 0,
        ),
        child: CommonOfflineBanner(
          isOffline: sync.isOffline,
          pendingCount: sync.pendingCount,
        ),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.title,
    required this.hint,
    required this.child,
    this.semanticSummary,
  });

  final String title;
  final String hint;
  final Widget child;
  final String? semanticSummary;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSize.padding_12),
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
      ),
    );
  }
}

class _NoData extends StatelessWidget {
  const _NoData();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSize.padding_16),
    child: Center(
      child: Text(
        context.l10n.chartNoData,
        style: AppFontStyles.appFont(
          fontSize: AppSize.fontSize_13,
          color: context.colors.textMuted,
        ),
      ),
    ),
  );
}

const List<Color> _palette = [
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

Color _paletteAt(int index) => _palette[index % _palette.length];

class _Overview extends StatelessWidget {
  const _Overview({required this.overview});

  final AnalyticsOverview overview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: _Stat(
                label: l10n.statSpent,
                amount: overview.spentMinor,
                color: colors.danger,
              ),
            ),
            const SizedBox(width: AppSize.space_8),
            Expanded(
              child: _Stat(
                label: l10n.statIncome,
                amount: overview.incomeMinor,
                color: colors.mintDeep,
              ),
            ),
            const SizedBox(width: AppSize.space_8),
            Expanded(
              child: _Stat(
                label: l10n.statSaved,
                amount: overview.savedMinor,
                color: colors.text,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSize.space_12),
        _Insights(overview: overview),
        const SizedBox(height: AppSize.space_12),
        _ChartCard(
          title: l10n.chartCategories,
          hint: l10n.chartCategoriesHint,
          semanticSummary: overview.categories
              .map((c) => '${c.name} ${c.sharePercent.toStringAsFixed(0)}%')
              .join(', '),
          child: overview.categories.isEmpty
              ? const _NoData()
              : _Donut(categories: overview.categories),
        ),
        _ChartCard(
          title: l10n.chartVersusLast,
          hint: l10n.chartVersusLastHint,
          child: overview.comparison.isEmpty
              ? const _NoData()
              : _Comparison(rows: overview.comparison),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.amount, required this.color});

  final String label;
  final int amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return CommonCard(
      isNested: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_12,
              color: colors.textMuted,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              MoneyFormat.rounded(amount),
              maxLines: 1,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_18,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Insights extends StatelessWidget {
  const _Insights({required this.overview});

  final AnalyticsOverview overview;

  String _text(AppLocalizations l10n, Insight insight) => switch (insight) {
    NoSpendingInsight() => l10n.insightNoSpending,
    ChangeInsight(:final percent, :final differenceMinor) =>
      percent > MonthAnalytics.sameBand
          ? l10n.insightMore(
              percent.abs().toStringAsFixed(0),
              MoneyFormat.rounded(differenceMinor),
            )
          : percent < -MonthAnalytics.sameBand
          ? l10n.insightLess(
              percent.abs().toStringAsFixed(0),
              MoneyFormat.rounded(differenceMinor),
            )
          : l10n.insightSame,
    TopCategoryInsight(
      :final categoryId,
      :final sharePercent,
      :final amountMinor,
    ) =>
      l10n.insightTopCategory(
        overview.nameOf(categoryId),
        sharePercent.toStringAsFixed(0),
        MoneyFormat.rounded(amountMinor),
      ),
    CategoryJumpInsight(:final categoryId, :final percent) => l10n.insightJump(
      overview.nameOf(categoryId),
      percent.toStringAsFixed(0),
    ),
    BusiestWeekdayInsight(:final weekday, :final averageMinor) =>
      l10n.insightBusiestDay(
        AppDateFormat.weekday(weekday),
        MoneyFormat.rounded(averageMinor),
      ),
    SavedInsight(:final ratePercent) => l10n.insightSaved(
      ratePercent.toStringAsFixed(0),
    ),
    OverspentIncomeInsight(:final overMinor) => l10n.insightOverspent(
      MoneyFormat.rounded(overMinor),
    ),
    BudgetOverInsight(:final overMinor) => l10n.insightBudgetOver(
      MoneyFormat.rounded(overMinor),
    ),
    BudgetOffPaceInsight(
      :final projectedMinor,
      :final overMinor,
      :final safePerDayMinor,
    ) =>
      l10n.insightBudgetOffPace(
        MoneyFormat.rounded(projectedMinor),
        MoneyFormat.rounded(overMinor),
        MoneyFormat.rounded(safePerDayMinor),
      ),
    BudgetOnTrackInsight(:final safePerDayMinor) => l10n.insightBudgetOnTrack(
      MoneyFormat.rounded(safePerDayMinor),
    ),
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return CommonCard(
      variant: CommonCardVariant.light,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.whatStandsOut,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_15,
              fontWeight: FontWeight.w500,
              color: colors.text,
            ),
          ),
          const SizedBox(height: AppSize.space_8),
          for (final insight in overview.insights)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSize.padding_8),
              child: Text(
                _text(l10n, insight),
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_13,
                  color: colors.text,
                  height: AppSize.lineHeight_relaxed,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Donut extends StatelessWidget {
  const _Donut({required this.categories});

  final List<NamedCategoryTotal> categories;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      children: [
        SizedBox(
          height: AppSize.height_180,
          child: PieChart(
            PieChartData(
              centerSpaceRadius: AppSize.height_50,
              sectionsSpace: AppSize.border_2,
              sections: [
                for (final (index, category) in categories.indexed)
                  PieChartSectionData(
                    value: _rupees(category.amountMinor),
                    color: _paletteAt(index),
                    radius: AppSize.height_24,
                    showTitle: false,
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSize.space_12),
        Wrap(
          spacing: AppSize.space_16,
          runSpacing: AppSize.space_8,
          children: [
            for (final (index, category) in categories.indexed)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: AppSize.width_10,
                    height: AppSize.width_10,
                    decoration: BoxDecoration(
                      color: _paletteAt(index),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: AppSize.space_6),
                  Text(
                    '${category.name} '
                    '${MoneyFormat.rounded(category.amountMinor)}',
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
    );
  }
}

class _Comparison extends StatelessWidget {
  const _Comparison({required this.rows});

  final List<NamedCategoryComparison> rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    var maxMinor = 1;
    for (final row in rows) {
      for (final value in [row.currentMinor, row.previousMinor]) {
        if (value > maxMinor) {
          maxMinor = value;
        }
      }
    }
    return Column(
      children: [
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSize.padding_12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        row.name,
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_13,
                          fontWeight: FontWeight.w500,
                          color: colors.text,
                        ),
                      ),
                    ),
                    Text(
                      '${MoneyFormat.rounded(row.currentMinor)} · '
                      '${MoneyFormat.rounded(row.previousMinor)}',
                      style: AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_12,
                        color: colors.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSize.space_4),
                CommonProgressBar(
                  percent: row.currentMinor * 100 / maxMinor,
                  fillColor: row.currentMinor > row.previousMinor
                      ? AppColors.chartExpense
                      : AppColors.chartIncome,
                  height: AppSize.height_12,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Trends extends StatelessWidget {
  const _Trends({required this.overview});

  final AnalyticsOverview overview;

  static const double _dayTickInterval = 7;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final hasTrend = overview.trend.any(
      (point) => point.spentMinor > 0 || point.incomeMinor > 0,
    );
    final axis = AppFontStyles.appFont(
      fontSize: AppSize.fontSize_10,
      color: colors.textMuted,
    );
    const noAxis = AxisTitles();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ChartCard(
          title: l10n.chartSixMonths,
          hint: l10n.chartSixMonthsHint,
          semanticSummary: overview.trend
              .map(
                (p) =>
                    '${AppDateFormat.monthShort(p.month)} '
                    '${l10n.legendSpent} ${MoneyFormat.rounded(p.spentMinor)}',
              )
              .join(', '),
          child: !hasTrend
              ? const _NoData()
              : SizedBox(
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
                              MoneyFormat.short(
                                (value * Money.paisePerRupee).round(),
                              ),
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
                              padding: const EdgeInsets.only(
                                top: AppSize.padding_4,
                              ),
                              child: Text(
                                AppDateFormat.monthShort(
                                  overview.trend[value.toInt()].month,
                                ),
                                style: axis,
                              ),
                            ),
                          ),
                        ),
                      ),
                      barGroups: [
                        for (final (index, point) in overview.trend.indexed)
                          BarChartGroupData(
                            x: index,
                            barRods: [
                              BarChartRodData(
                                toY: _rupees(point.incomeMinor),
                                color: AppColors.chartIncome,
                                width: AppSize.width_10,
                              ),
                              BarChartRodData(
                                toY: _rupees(point.spentMinor),
                                color: AppColors.chartExpense,
                                width: AppSize.width_10,
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
        ),
        _ChartCard(
          title: l10n.chartDaily,
          hint: l10n.chartDailyHint,
          child: overview.spentMinor == 0
              ? const _NoData()
              : SizedBox(
                  height: AppSize.height_160,
                  child: LineChart(
                    LineChartData(
                      gridData: const FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        leftTitles: noAxis,
                        rightTitles: noAxis,
                        topTitles: noAxis,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: _dayTickInterval,
                            getTitlesWidget: (value, meta) =>
                                Text(value.toInt().toString(), style: axis),
                          ),
                        ),
                      ),
                      lineBarsData: [
                        LineChartBarData(
                          spots: [
                            for (final point in overview.daily)
                              FlSpot(
                                point.date.day.toDouble(),
                                _rupees(point.runningMinor),
                              ),
                          ],
                          isCurved: true,
                          preventCurveOverShooting: true,
                          color: AppColors.chartSavings,
                          barWidth: AppSize.border_2,
                          dotData: const FlDotData(show: false),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
        _ChartCard(
          title: l10n.chartWeekdays,
          hint: l10n.chartWeekdaysHint,
          child: overview.weekdays.every((point) => point.dateCount == 0)
              ? const _NoData()
              : SizedBox(
                  height: AppSize.height_160,
                  child: BarChart(
                    BarChartData(
                      gridData: const FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        leftTitles: noAxis,
                        rightTitles: noAxis,
                        topTitles: noAxis,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) => Text(
                              AppDateFormat.weekday(value.toInt() + 1),
                              style: axis,
                            ),
                          ),
                        ),
                      ),
                      barGroups: [
                        for (final point in overview.weekdays)
                          BarChartGroupData(
                            x: point.weekday - 1,
                            barRods: [
                              BarChartRodData(
                                toY: _rupees(point.averageMinor),
                                color: AppColors.chartSky,
                                width: AppSize.width_10,
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

class _BudgetTab extends StatelessWidget {
  const _BudgetTab({required this.overview});

  final AnalyticsOverview overview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final budget = overview.budget;
    if (budget == null) {
      return CommonCard(
        child: Column(
          children: [
            Text(
              l10n.budgetNone,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_15,
                fontWeight: FontWeight.w500,
                color: colors.text,
              ),
            ),
            const SizedBox(height: AppSize.space_4),
            Text(
              l10n.budgetNoneHint,
              textAlign: TextAlign.center,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_12,
                color: colors.textMuted,
              ),
            ),
            const SizedBox(height: AppSize.space_16),
            CommonButton(
              label: l10n.createBudget,
              isUppercase: false,
              onPressed: () => context.pushNamed(AppRouter.budgetName),
            ),
          ],
        ),
      );
    }
    final stats = [
      (l10n.budgetLeft, MoneyFormat.rounded(budget.remainingMinor)),
      (l10n.budgetSafePerDay, MoneyFormat.rounded(budget.safePerDayMinor)),
      (l10n.budgetDaysLeft, '${budget.daysLeft}'),
      (l10n.budgetProjection, MoneyFormat.rounded(budget.projectedMinor)),
    ];
    final tileWidth =
        (MediaQuery.sizeOf(context).width -
            AppSize.padding_32 -
            AppSize.space_8) /
        2;
    const noAxis = AxisTitles();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CommonCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.budgetProgress,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_15,
                  fontWeight: FontWeight.w500,
                  color: colors.text,
                ),
              ),
              const SizedBox(height: AppSize.space_12),
              CommonProgressBar(percent: budget.percentUsed.toDouble()),
              const SizedBox(height: AppSize.space_8),
              Text(
                '${l10n.amountOfLimit(MoneyFormat.rounded(budget.spentMinor), MoneyFormat.rounded(budget.budget.amountMinor))}'
                ' · ${l10n.budgetUsedPercent(budget.percentUsed.toString())}',
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_12,
                  color: colors.textMuted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSize.space_12),
        Wrap(
          spacing: AppSize.space_8,
          runSpacing: AppSize.space_8,
          children: [
            for (final (label, value) in stats)
              SizedBox(
                width: tileWidth,
                child: CommonCard(
                  isNested: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_12,
                          color: colors.textMuted,
                        ),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          value,
                          maxLines: 1,
                          style: AppFontStyles.appFont(
                            fontSize: AppSize.fontSize_18,
                            fontWeight: FontWeight.w500,
                            color: colors.text,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSize.space_12),
        _ChartCard(
          title: l10n.budgetBurn,
          hint: l10n.budgetBurnHint,
          child: SizedBox(
            height: AppSize.height_200,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: const FlTitlesData(
                  leftTitles: noAxis,
                  rightTitles: noAxis,
                  topTitles: noAxis,
                  bottomTitles: noAxis,
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: [
                      for (final point in budget.burn)
                        FlSpot(point.day.toDouble(), _rupees(point.idealMinor)),
                    ],
                    color: AppColors.chartIdeal,
                    barWidth: AppSize.border_2,
                    dashArray: const [6, 4],
                    dotData: const FlDotData(show: false),
                  ),
                  LineChartBarData(
                    spots: [
                      for (final point in budget.burn)
                        if (point.actualMinor case final actual?)
                          FlSpot(point.day.toDouble(), _rupees(actual)),
                    ],
                    isCurved: true,
                    preventCurveOverShooting: true,
                    color: budget.status == BudgetStatus.over
                        ? AppColors.chartOver
                        : AppColors.chartSavings,
                    barWidth: AppSize.border_2,
                    dotData: const FlDotData(show: false),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
