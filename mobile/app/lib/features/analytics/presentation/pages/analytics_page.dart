import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_card.dart';
import 'package:flutter_app/common_components/common_month_switcher.dart';
import 'package:flutter_app/common_components/common_offline_banner.dart';
import 'package:flutter_app/common_components/common_progress_bar.dart';
import 'package:flutter_app/common_components/common_segmented_tabs.dart';
import 'package:flutter_app/common_components/common_skeleton.dart';
import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/constants/app_assets.dart';
import 'package:flutter_app/common_components/common_illustration.dart';
import 'package:flutter_app/core/domain/budget_math.dart';
import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/month_analytics.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/routing/app_router.dart';
import 'package:flutter_app/core/utils/date_format.dart';
import 'package:flutter_app/core/utils/money_format.dart';
import 'package:flutter_app/features/analytics/domain/entities/analytics_overview.dart';
import 'package:flutter_app/features/analytics/presentation/bloc/analytics_bloc.dart';
import 'package:flutter_app/features/analytics/presentation/bloc/analytics_event.dart';
import 'package:flutter_app/features/analytics/presentation/bloc/analytics_state.dart';
import 'package:flutter_app/features/analytics/presentation/widgets/analytics_charts.dart';
import 'package:flutter_app/features/analytics/presentation/widgets/history_tab.dart';
import 'package:flutter_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_app/features/data_sync/presentation/bloc/data_sync_bloc.dart';
import 'package:flutter_app/features/data_sync/presentation/bloc/data_sync_state.dart';
import 'package:flutter_app/l10n/generated/app_localizations.dart';

/// Analytics tab (`Stats.tsx`): this device's records month by month, or the
/// account analytics from the server.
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

class _AnalyticsView extends StatelessWidget {
  const _AnalyticsView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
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
          Row(
            children: [
              Icon(
                LucideIcons.chartColumn,
                size: AppSize.icon_20,
                color: colors.textMuted,
              ),
              const SizedBox(width: AppSize.space_8),
              Text(
                l10n.analyticsTitle,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_20,
                  fontWeight: FontWeight.w500,
                  color: colors.text,
                ),
              ),
            ],
          ),
          const _OfflineBanner(),
          const SizedBox(height: AppSize.space_16),
          BlocBuilder<AnalyticsBloc, AnalyticsState>(
            buildWhen: (previous, current) =>
                previous.activeSource != current.activeSource ||
                previous.tab != current.tab ||
                previous.month != current.month ||
                previous.overview != current.overview,
            builder: (context, state) {
              final sourceSwitch = CommonSegmentedTabs<AnalyticsSource>(
                selected: state.activeSource,
                tabs: [
                  (AnalyticsSource.device, l10n.sourceDevice),
                  (AnalyticsSource.account, l10n.sourceAccount),
                ],
                onChanged: (source) => bloc.add(SelectAnalyticsSource(source)),
              );
              if (state.activeSource == AnalyticsSource.account) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    sourceSwitch,
                    const SizedBox(height: AppSize.space_16),
                    const HistoryTab(),
                  ],
                );
              }
              final overview = state.overview;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  sourceSwitch,
                  const SizedBox(height: AppSize.space_16),
                  CommonMonthSwitcher(
                    month: state.month,
                    onPrevious: () => bloc.add(const ChangeAnalyticsMonth(-1)),
                    onNext: () => bloc.add(const ChangeAnalyticsMonth(1)),
                  ),
                  const SizedBox(height: AppSize.space_16),
                  CommonSegmentedTabs<AnalyticsTab>(
                    selected: state.tab,
                    tabs: [
                      (AnalyticsTab.overview, l10n.tabOverview),
                      (AnalyticsTab.trends, l10n.tabTrends),
                      (AnalyticsTab.budget, l10n.tabBudget),
                    ],
                    onChanged: (tab) => bloc.add(SelectAnalyticsTab(tab)),
                  ),
                  const SizedBox(height: AppSize.space_20),
                  if (overview == null)
                    const CommonSkeleton(
                      height: AppSize.height_200,
                      radius: AppSize.radius_28,
                    )
                  else
                    switch (state.tab) {
                      AnalyticsTab.overview => _Overview(
                        overview: overview,
                        month: state.month,
                      ),
                      AnalyticsTab.trends => _Trends(overview: overview),
                      AnalyticsTab.budget => _BudgetTab(overview: overview),
                    },
                ],
              );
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

class _Overview extends StatelessWidget {
  const _Overview({required this.overview, required this.month});

  final AnalyticsOverview overview;
  final YearMonth month;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final currentLabel = AppDateFormat.monthShort(month);
    final previousLabel = AppDateFormat.monthShort(month.addMonths(-1));
    final hasExpenses = overview.spentMinor > 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SummaryCards(overview: overview, previousLabel: previousLabel),
        const SizedBox(height: AppSize.space_20),
        AnalyticsChartCard(
          title: l10n.whatStandsOut,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: _Insights(overview: overview)),
              const SizedBox(width: AppSize.space_12),
              const SizedBox.square(
                dimension: AppSize.height_64,
                child: CommonIllustration(
                  asset: AppAssets.analyticsInsights,
                  fallbackSize: AppSize.height_32,
                ),
              ),
            ],
          ),
        ),
        AnalyticsChartCard(
          title: l10n.chartCategories,
          subtitle: l10n.chartCategoriesHint,
          isEmpty: !hasExpenses,
          emptyText: l10n.chartNoExpenses,
          emptyArt: AppAssets.analyticsNoSpending,
          semanticSummary: overview.categories
              .map((c) => '${c.name} ${c.sharePercent.toStringAsFixed(0)}%')
              .join(', '),
          child: CategoryDonut(
            centerLabel: l10n.statSpent,
            slices: [
              for (final category in overview.categories)
                (
                  name: category.name,
                  amountMinor: category.amountMinor,
                  color: null,
                ),
            ],
          ),
        ),
        AnalyticsChartCard(
          title: l10n.chartMonthVsMonth(currentLabel, previousLabel),
          subtitle: l10n.chartVersusLastHint,
          isEmpty: overview.comparison.isEmpty,
          emptyText: l10n.chartCompareEmpty,
          child: HorizontalBarChart(
            labelWidth: AppSize.width_92,
            minHeight: AppSize.height_120,
            rowHeight: AppSize.height_40,
            first: (name: previousLabel, color: ChartPalette.previous(context)),
            second: (name: currentLabel, color: colors.mintDeep),
            rows: [
              for (final row in overview.comparison.take(_compareRows))
                (
                  name: row.name,
                  firstMinor: row.previousMinor,
                  secondMinor: row.currentMinor,
                ),
            ],
          ),
        ),
        AnalyticsChartCard(
          title: l10n.chartAccounts,
          subtitle: l10n.chartAccountsHint,
          isEmpty: overview.accounts.isEmpty,
          emptyText: l10n.chartNoTransactions,
          child: HorizontalBarChart(
            labelWidth: AppSize.width_64,
            minHeight: AppSize.height_120,
            rowHeight: AppSize.height_40,
            first: (name: l10n.legendIn, color: AppColors.chartIncome),
            second: (name: l10n.legendOut, color: AppColors.chartExpense),
            rows: [
              for (final account in overview.accounts)
                (
                  name: account.name,
                  firstMinor: account.incomeMinor,
                  secondMinor: account.expenseMinor,
                ),
            ],
          ),
        ),
      ],
    );
  }

  static const int _compareRows = 6;
}

/// Ink "Spent" card with the one big figure, then Income and Saved as
/// plain cards side by side.
class _SummaryCards extends StatelessWidget {
  const _SummaryCards({required this.overview, required this.previousLabel});

  final AnalyticsOverview overview;
  final String previousLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final label = AppFontStyles.appFont(
      fontSize: AppSize.fontSize_12,
      color: colors.textMuted,
    );
    final rate = overview.savingsRate;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CommonCard(
          variant: CommonCardVariant.ink,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.statSpent,
                      style: label.copyWith(color: colors.textOnInkMuted),
                    ),
                    const SizedBox(height: AppSize.space_4),
                    FittedBox(
                      alignment: Alignment.centerLeft,
                      fit: BoxFit.scaleDown,
                      child: Text(
                        MoneyFormat.rounded(overview.spentMinor),
                        style:
                            AppFontStyles.appFont(
                              fontSize: AppSize.fontSize_32,
                              fontWeight: FontWeight.w500,
                              color: colors.textOnInk,
                            ).copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                      ),
                    ),
                    ChangeBadge(
                      change: overview.spentChange,
                      previousLabel: previousLabel,
                      isOnInk: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSize.space_8),
              const SizedBox.square(
                dimension: AppSize.height_96,
                child: CommonIllustration(
                  asset: AppAssets.analyticsSpent,
                  fallbackSize: AppSize.height_48,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSize.space_12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: CommonCard(
                  isNested: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.statIncome, style: label),
                      const SizedBox(height: AppSize.space_4),
                      _BigAmount(
                        text: MoneyFormat.rounded(overview.incomeMinor),
                        color: colors.text,
                      ),
                      ChangeBadge(
                        change: overview.incomeChange,
                        previousLabel: previousLabel,
                        higherIsBetter: true,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSize.space_12),
              Expanded(
                child: CommonCard(
                  isNested: true,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.statSaved, style: label),
                            const SizedBox(height: AppSize.space_4),
                            _BigAmount(
                              text:
                                  '${overview.savedMinor < 0 ? '-' : ''}'
                                  '${MoneyFormat.rounded(overview.savedMinor.abs())}',
                              color: overview.savedMinor < 0
                                  ? colors.danger
                                  : colors.text,
                            ),
                            Text(
                              rate == null
                                  ? l10n.noIncomeYet
                                  : l10n.percentOfIncome(
                                      rate.toStringAsFixed(0),
                                    ),
                              style: label,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSize.space_8),
                      const SizedBox(
                        width: AppSize.width_48,
                        height: AppSize.height_64,
                        child: CommonIllustration(
                          asset: AppAssets.analyticsSaved,
                          fallbackSize: AppSize.height_32,
                        ),
                      ),
                    ],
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

class _BigAmount extends StatelessWidget {
  const _BigAmount({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => FittedBox(
    alignment: Alignment.centerLeft,
    fit: BoxFit.scaleDown,
    child: Text(
      text,
      maxLines: 1,
      style: AppFontStyles.appFont(
        fontSize: AppSize.fontSize_22,
        fontWeight: FontWeight.w500,
        color: color,
      ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
    ),
  );
}

enum _Tone { good, warn, info }

class _Insights extends StatelessWidget {
  const _Insights({required this.overview});

  final AnalyticsOverview overview;

  /// Tones from `buildInsights` in `analytics.ts`.
  _Tone _tone(Insight insight) => switch (insight) {
    ChangeInsight(:final percent) =>
      percent > MonthAnalytics.sameBand
          ? _Tone.warn
          : percent < -MonthAnalytics.sameBand
          ? _Tone.good
          : _Tone.info,
    CategoryJumpInsight() ||
    OverspentIncomeInsight() ||
    BudgetOverInsight() ||
    BudgetOffPaceInsight() => _Tone.warn,
    SavedInsight() || BudgetOnTrackInsight() => _Tone.good,
    NoSpendingInsight() ||
    TopCategoryInsight() ||
    BusiestWeekdayInsight() => _Tone.info,
  };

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, insight) in overview.insights.indexed)
          Padding(
            padding: EdgeInsets.only(top: index == 0 ? 0 : AppSize.padding_8),
            // A tone dot instead of a tinted box, so the list reads as
            // notes, not alerts.
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: AppSize.padding_8),
                  child: Container(
                    width: AppSize.width_8,
                    height: AppSize.width_8,
                    decoration: BoxDecoration(
                      color: switch (_tone(insight)) {
                        _Tone.good => colors.mintDeep,
                        _Tone.warn => AppColors.amber800,
                        _Tone.info => colors.textMuted,
                      },
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(width: AppSize.space_12),
                Expanded(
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
          ),
      ],
    );
  }
}

class _Trends extends StatelessWidget {
  const _Trends({required this.overview});

  final AnalyticsOverview overview;

  static const int _dayLabelEvery = 5;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final trend = overview.trend;
    final hasTrend = trend.any((p) => p.spentMinor > 0 || p.incomeMinor > 0);
    final hasExpenses = overview.spentMinor > 0;
    final weekdays = overview.weekdays;
    final weekdayMax = weekdays.fold<int>(
      0,
      (max, p) => p.averageMinor > max ? p.averageMinor : max,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnalyticsChartCard(
          title: l10n.chartSixMonths,
          subtitle: l10n.chartSixMonthsHint,
          isEmpty: !hasTrend,
          emptyText: l10n.chartNotEnoughHistory,
          emptyArt: AppAssets.analyticsNoHistory,
          child: Column(
            children: [
              ComboChart(
                height: AppSize.height_200,
                maxBarWidth: AppSize.width_22,
                labels: [
                  for (final p in trend) AppDateFormat.monthShort(p.month),
                ],
                bars: [
                  (
                    name: l10n.legendIncome,
                    color: AppColors.chartIncome,
                    valuesMinor: [for (final p in trend) p.incomeMinor],
                    stack: false,
                    colors: null,
                  ),
                  (
                    name: l10n.legendExpenses,
                    color: AppColors.chartExpense,
                    valuesMinor: [for (final p in trend) p.spentMinor],
                    stack: false,
                    colors: null,
                  ),
                ],
                line: (
                  name: l10n.legendSavings,
                  color: AppColors.chartSavings,
                  valuesMinor: [
                    for (final p in trend) p.incomeMinor - p.spentMinor,
                  ],
                  showDots: true,
                  rightAxis: false,
                ),
              ),
              const SizedBox(height: AppSize.space_8),
              Row(
                children: [
                  for (final p in trend)
                    Expanded(
                      child: _RateCell(
                        label: AppDateFormat.monthShort(p.month),
                        rate: MonthAnalytics.savingsRate(
                          p.incomeMinor,
                          p.spentMinor,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSize.space_4),
              Text(
                l10n.chartSavingsRateCaption,
                textAlign: TextAlign.center,
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_12,
                  color: colors.textMuted,
                ),
              ),
            ],
          ),
        ),
        AnalyticsChartCard(
          title: l10n.chartDaily,
          subtitle: l10n.chartDailyHint,
          isEmpty: !hasExpenses,
          emptyText: l10n.chartNoExpenses,
          emptyArt: AppAssets.analyticsNoSpending,
          child: ComboChart(
            height: AppSize.height_140,
            maxBarWidth: AppSize.width_14,
            barRadius: AppSize.chartDayBarRadius,
            labelEvery: _dayLabelEvery,
            labels: [for (final d in overview.daily) '${d.date.day}'],
            tooltipTitle: (index) =>
                l10n.chartDayTitle('${overview.daily[index].date.day}'),
            bars: [
              (
                name: l10n.legendSpentThatDay,
                color: AppColors.chartExpense,
                valuesMinor: [for (final d in overview.daily) d.spentMinor],
                stack: false,
                colors: null,
              ),
            ],
            line: (
              name: l10n.legendRunningTotal,
              color: AppColors.chartSavings,
              valuesMinor: [for (final d in overview.daily) d.runningMinor],
              showDots: false,
              rightAxis: true,
            ),
          ),
        ),
        AnalyticsChartCard(
          title: l10n.chartWeekdays,
          subtitle: l10n.chartWeekdaysHint,
          isEmpty: !hasExpenses,
          emptyText: l10n.chartNoExpenses,
          child: ComboChart(
            height: AppSize.height_120,
            maxBarWidth: AppSize.width_30,
            showLegend: false,
            labels: [
              for (final p in weekdays) AppDateFormat.weekday(p.weekday),
            ],
            bars: [
              (
                name: l10n.legendAveragePerDay,
                color: ChartPalette.previous(context),
                valuesMinor: [for (final p in weekdays) p.averageMinor],
                stack: false,
                // Only the busiest day carries the accent.
                colors: [
                  for (final p in weekdays)
                    p.averageMinor == weekdayMax && weekdayMax > 0
                        ? colors.mintDeep
                        : ChartPalette.previous(context),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RateCell extends StatelessWidget {
  const _RateCell({required this.label, required this.rate});

  final String label;
  final double? rate;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final rate = this.rate;
    return Column(
      children: [
        Text(
          label,
          style: AppFontStyles.appFont(
            fontSize: AppSize.fontSize_11,
            color: colors.textMuted,
          ),
        ),
        Text(
          rate == null ? '–' : '${rate.toStringAsFixed(0)}%',
          style: AppFontStyles.appFont(
            fontSize: AppSize.fontSize_11,
            fontWeight: FontWeight.w500,
            color: rate == null || rate >= 0 ? colors.text : colors.danger,
          ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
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
    final budget = overview.budget;
    if (budget == null) {
      return const _NoBudget();
    }
    final start = budget.budget.startDate;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _BudgetCard(budget: budget),
        const SizedBox(height: AppSize.space_20),
        AnalyticsChartCard(
          title: l10n.budgetBurn,
          subtitle: l10n.budgetBurnHint,
          child: BudgetBurnChart(
            limitMinor: budget.budget.amountMinor,
            days: [
              for (final point in budget.burn)
                (
                  label: AppDateFormat.dayMonth(start.addDays(point.day - 1)),
                  idealMinor: point.idealMinor,
                  actualMinor: point.actualMinor,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Ink "Your budget" card: status chip, spent of limit, bar, three tiles and
/// the pace message.
class _BudgetCard extends StatelessWidget {
  const _BudgetCard({required this.budget});

  final BudgetAnalytics budget;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final muted = AppFontStyles.appFont(
      fontSize: AppSize.fontSize_12,
      color: colors.textOnInkMuted,
    );
    final limit = budget.budget.amountMinor;
    final remaining = budget.remainingMinor;
    final isOverPace = budget.projectedMinor > limit;
    final endDate = budget.budget.endDate.toApiDate();
    final tiles = [
      (
        remaining >= 0 ? l10n.budgetLeft : l10n.budgetOverBy,
        MoneyFormat.rounded(remaining.abs()),
        remaining >= 0 ? colors.mint : AppColors.dangerDark,
      ),
      (
        l10n.budgetSafePerDay,
        budget.daysLeft > 0 ? MoneyFormat.rounded(budget.safePerDayMinor) : '–',
        colors.textOnInk,
      ),
      (l10n.budgetDaysLeft, '${budget.daysLeft}', colors.textOnInk),
    ];
    return CommonCard(
      variant: CommonCardVariant.ink,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.yourBudget,
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_15,
                    fontWeight: FontWeight.w500,
                    color: colors.textOnInk,
                  ),
                ),
              ),
              Text(
                switch (budget.status) {
                  BudgetStatus.safe => l10n.budgetOnTrack,
                  BudgetStatus.over => l10n.budgetOverBudget,
                  BudgetStatus.watch => l10n.budgetWatchOut,
                },
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_12,
                  fontWeight: FontWeight.w500,
                  color: switch (budget.status) {
                    BudgetStatus.safe => colors.mint,
                    BudgetStatus.over => AppColors.dangerDark,
                    BudgetStatus.watch => colors.textOnInkMuted,
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSize.space_16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: FittedBox(
                  alignment: Alignment.centerLeft,
                  fit: BoxFit.scaleDown,
                  child: Text(
                    MoneyFormat.rounded(budget.spentMinor),
                    style:
                        AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_32,
                          fontWeight: FontWeight.w500,
                          color: colors.textOnInk,
                        ).copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: AppSize.padding_8),
                child: Text(
                  l10n.budgetOfLimit(MoneyFormat.rounded(limit)),
                  style: muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSize.space_12),
          CommonProgressBar(
            percent: budget.percentUsed.toDouble(),
            isOnInk: true,
          ),
          const SizedBox(height: AppSize.space_12),
          Text(
            l10n.budgetUsedRange(
              '${budget.percentUsed}',
              budget.budget.startDate.toApiDate(),
              endDate,
            ),
            style: muted,
          ),
          const SizedBox(height: AppSize.space_16),
          Row(
            children: [
              for (final (index, (label, value, color)) in tiles.indexed) ...[
                if (index > 0) const SizedBox(width: AppSize.space_8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(AppSize.padding_12),
                    decoration: BoxDecoration(
                      color: colors.inkSoft,
                      borderRadius: BorderRadius.circular(AppSize.radius_16),
                    ),
                    child: Column(
                      children: [
                        Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: muted,
                        ),
                        const SizedBox(height: AppSize.space_4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            value,
                            maxLines: 1,
                            style:
                                AppFontStyles.appFont(
                                  fontSize: AppSize.fontSize_15,
                                  fontWeight: FontWeight.w500,
                                  color: color,
                                ).copyWith(
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (budget.daysElapsed > 0 && budget.daysLeft > 0) ...[
            const SizedBox(height: AppSize.space_16),
            Text.rich(
              TextSpan(
                style: AppFontStyles.appFont(
                  fontSize: AppSize.fontSize_13,
                  color: colors.textOnInkMuted,
                  height: AppSize.lineHeight_relaxed,
                ),
                children: [
                  TextSpan(text: l10n.budgetPaceBefore),
                  TextSpan(
                    text: MoneyFormat.rounded(budget.projectedMinor),
                    style: AppFontStyles.appFont(
                      fontSize: AppSize.fontSize_13,
                      fontWeight: FontWeight.w500,
                      color: isOverPace ? AppColors.dangerDark : colors.mint,
                    ),
                  ),
                  TextSpan(text: l10n.budgetPaceAfter(endDate)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NoBudget extends StatelessWidget {
  const _NoBudget();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return CommonCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSize.padding_16,
        vertical: AppSize.padding_32,
      ),
      child: Column(
        children: [
          const SizedBox(
            height: AppSize.height_140,
            child: CommonIllustration(
              asset: AppAssets.analyticsNoBudget,
              fallbackSize: AppSize.height_56,
            ),
          ),
          const SizedBox(height: AppSize.space_12),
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
          Material(
            color: colors.ink,
            shape: const StadiumBorder(),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () => context.pushNamed(AppRouter.budgetName),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSize.padding_20,
                  vertical: AppSize.padding_12,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      LucideIcons.circlePlus,
                      size: AppSize.icon_14,
                      color: colors.textOnInk,
                    ),
                    const SizedBox(width: AppSize.space_8),
                    Text(
                      l10n.createBudget,
                      style: AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_14,
                        fontWeight: FontWeight.w500,
                        color: colors.textOnInk,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
