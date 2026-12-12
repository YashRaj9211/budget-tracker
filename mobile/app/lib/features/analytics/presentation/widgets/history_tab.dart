import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_illustration.dart';
import 'package:flutter_app/common_components/common_card.dart';
import 'package:flutter_app/core/constants/app_assets.dart';
import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_durations.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/utils/money_format.dart';
import 'package:flutter_app/features/analytics/domain/entities/history_entity.dart';
import 'package:flutter_app/features/analytics/presentation/bloc/history_bloc.dart';
import 'package:flutter_app/features/analytics/presentation/widgets/analytics_charts.dart';

/// "My account" analytics (`AccountAnalytics.tsx`): server totals over 3, 6
/// or 12 months.
class HistoryTab extends StatefulWidget {
  const HistoryTab({super.key});

  @override
  State<HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<HistoryTab> {
  static const List<int> _ranges = [3, 6, 12];
  static const int _groupRows = 6;

  @override
  void initState() {
    super.initState();
    final bloc = context.read<HistoryBloc>();
    bloc.add(LoadHistory(months: bloc.state.months));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return BlocBuilder<HistoryBloc, HistoryState>(
      builder: (context, state) {
        final history = state.history;
        final Widget body;
        if (state.status == HistoryStatus.failure) {
          body = Container(
            padding: const EdgeInsets.all(AppSize.padding_12),
            decoration: BoxDecoration(
              color: colors.dangerSoft,
              borderRadius: BorderRadius.circular(AppSize.radius_16),
            ),
            child: Text(
              l10n.accountAnalyticsError,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_12,
                fontWeight: FontWeight.w500,
                color: colors.danger,
              ),
            ),
          );
        } else if (history == null) {
          body = Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSize.padding_40),
            child: Text(
              l10n.loadingEllipsis,
              textAlign: TextAlign.center,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_14,
                color: colors.textMuted,
              ),
            ),
          );
        } else {
          body = _AccountBody(history: history, groupRows: _groupRows);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _RangeSwitch(
              ranges: _ranges,
              selected: state.months,
              onSelect: (months) =>
                  context.read<HistoryBloc>().add(LoadHistory(months: months)),
            ),
            const SizedBox(height: AppSize.space_16),
            body,
          ],
        );
      },
    );
  }
}

/// Small surface pill with "3 months / 6 months / 12 months".
class _RangeSwitch extends StatelessWidget {
  const _RangeSwitch({
    required this.ranges,
    required this.selected,
    required this.onSelect,
  });

  final List<int> ranges;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final radius = BorderRadius.circular(AppSize.radius_full);
    return Container(
      padding: const EdgeInsets.all(AppSize.padding_4),
      decoration: BoxDecoration(color: colors.surface, borderRadius: radius),
      child: Row(
        children: [
          for (final (index, range) in ranges.indexed) ...[
            if (index > 0) const SizedBox(width: AppSize.space_4),
            Expanded(
              child: Semantics(
                button: true,
                selected: range == selected,
                child: Material(
                  color: range == selected ? colors.ink : AppColors.transparent,
                  borderRadius: radius,
                  child: InkWell(
                    borderRadius: radius,
                    onTap: () => onSelect(range),
                    child: AnimatedContainer(
                      duration: AppDurations.fast,
                      constraints: const BoxConstraints(
                        minHeight: AppSize.height_32,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        l10n.rangeMonths('$range'),
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_12,
                          fontWeight: FontWeight.w500,
                          color: range == selected
                              ? colors.textOnInk
                              : colors.textMuted,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AccountBody extends StatelessWidget {
  const _AccountBody({required this.history, required this.groupRows});

  final HistoryEntity history;
  final int groupRows;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final trend = history.trend;
    final isEmpty = trend.every((m) => m.spentMinor == 0 && m.lentMinor == 0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CommonCard(
          variant: CommonCardVariant.mint,
          padding: const EdgeInsets.all(AppSize.padding_20),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.spentInMonths('${history.months}'),
                      style: AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_12,
                        color: AppColors.textOnAccentMuted,
                      ),
                    ),
                    const SizedBox(height: AppSize.space_4),
                    FittedBox(
                      alignment: Alignment.centerLeft,
                      fit: BoxFit.scaleDown,
                      child: Text(
                        MoneyFormat.rounded(history.totalSpentMinor),
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_26,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textOnAccent,
                        ),
                      ),
                    ),
                    ChangeBadge(
                      change: history.lastMonthMinor > 0
                          ? history.changePercent
                          : null,
                      previousLabel: null,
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
        const SizedBox(height: AppSize.space_20),
        AnalyticsChartCard(
          title: l10n.historyMonthly,
          subtitle: l10n.historyMonthlyHint,
          isEmpty: isEmpty,
          emptyText: l10n.accountNoSpending,
          emptyArt: AppAssets.analyticsNoSpending,
          child: ComboChart(
            height: AppSize.height_200,
            maxBarWidth: AppSize.width_28,
            labels: [for (final m in trend) m.label],
            bars: [
              (
                name: l10n.legendPersonal,
                color: AppColors.chartSky,
                valuesMinor: [for (final m in trend) m.personalMinor],
                stack: true,
                colors: null,
              ),
              (
                name: l10n.legendShared,
                color: AppColors.chartLavender,
                valuesMinor: [for (final m in trend) m.sharedMinor],
                stack: true,
                colors: null,
              ),
            ],
            line: (
              name: l10n.legendLent,
              color: AppColors.chartMint,
              valuesMinor: [for (final m in trend) m.lentMinor],
              showDots: true,
              rightAxis: false,
            ),
          ),
        ),
        AnalyticsChartCard(
          title: l10n.historyByCategory,
          isEmpty: history.categories.isEmpty,
          emptyText: l10n.accountNoCategories,
          child: CategoryDonut(
            centerLabel: l10n.statSpent,
            slices: [
              for (final category in history.categories)
                (
                  name: category.name,
                  amountMinor: category.amountMinor,
                  color: switch (category.colorValue) {
                    final value? => Color(value),
                    null => null,
                  },
                ),
            ],
          ),
        ),
        AnalyticsChartCard(
          title: l10n.historyGroups,
          subtitle: l10n.historyGroupsHint,
          isEmpty: history.groups.isEmpty,
          emptyText: l10n.accountNoGroups,
          child: HorizontalBarChart(
            labelWidth: AppSize.width_92,
            minHeight: AppSize.height_150,
            rowHeight: AppSize.height_56,
            first: (
              name: l10n.legendGroupTotal,
              color: ChartPalette.previous(context),
            ),
            second: (name: l10n.legendMyShare, color: AppColors.chartLavender),
            rows: [
              for (final group in history.groups.take(groupRows))
                (
                  name: group.name,
                  firstMinor: group.totalMinor,
                  secondMinor: group.shareMinor,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
