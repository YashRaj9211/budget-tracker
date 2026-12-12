import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_button.dart';
import 'package:flutter_app/common_components/common_card.dart';
import 'package:flutter_app/common_components/common_chip.dart';
import 'package:flutter_app/common_components/common_illustration.dart';
import 'package:flutter_app/common_components/common_progress_bar.dart';
import 'package:flutter_app/core/constants/app_assets.dart';
import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/domain/budget_math.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/routing/app_router.dart';
import 'package:flutter_app/core/utils/date_format.dart';
import 'package:flutter_app/core/utils/money_format.dart';

/// `DailyBudgetCard.tsx`. Always about today, whatever month is shown.
class HomeBudgetCard extends StatelessWidget {
  const HomeBudgetCard({
    super.key,
    required this.summary,
    required this.isFiltering,
    this.onToggleFilter,
  });

  final BudgetCardSummary? summary;
  final bool isFiltering;
  final VoidCallback? onToggleFilter;

  @override
  Widget build(BuildContext context) {
    final current = summary;
    return current == null
        ? const _NoBudget()
        : _ActiveBudget(
            summary: current,
            isFiltering: isFiltering,
            onTap: onToggleFilter,
          );
  }
}

class _NoBudget extends StatelessWidget {
  const _NoBudget();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return CommonCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSize.padding_16,
        vertical: AppSize.padding_32,
      ),
      child: Column(
        children: [
          Icon(
            LucideIcons.calendarRange,
            size: AppSize.icon_28,
            color: colors.textMuted,
          ),
          const SizedBox(height: AppSize.space_12),
          Text(
            l10n.noActiveBudget,
            textAlign: TextAlign.center,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_15,
              fontWeight: FontWeight.w500,
              color: colors.text,
            ),
          ),
          const SizedBox(height: AppSize.space_4),
          Text(
            l10n.noActiveBudgetBody,
            textAlign: TextAlign.center,
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_12,
              color: colors.textMuted,
            ),
          ),
          const SizedBox(height: AppSize.space_20),
          CommonButton(
            label: l10n.createBudget,
            leadingIcon: LucideIcons.circlePlus,
            isUppercase: false,
            labelFontSize: AppSize.fontSize_14,
            height: AppSize.height_44,
            onPressed: () => context.pushNamed(AppRouter.budgetName),
          ),
        ],
      ),
    );
  }
}

class _ActiveBudget extends StatelessWidget {
  const _ActiveBudget({
    required this.summary,
    required this.isFiltering,
    this.onTap,
  });

  final BudgetCardSummary summary;
  final bool isFiltering;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final budget = summary.budget;
    final mutedStyle = AppFontStyles.appFont(
      fontSize: AppSize.fontSize_12,
      color: colors.textOnInkMuted,
    );
    return Semantics(
      toggled: isFiltering,
      child: CommonCard(
        variant: CommonCardVariant.ink,
        onTap: onTap,
        padding: const EdgeInsets.all(AppSize.padding_20),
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
                        l10n.budgetTitle,
                        style: AppFontStyles.appFont(
                          fontSize: AppSize.fontSize_15,
                          fontWeight: FontWeight.w500,
                          color: colors.textOnInk,
                        ),
                      ),
                      const SizedBox(height: AppSize.space_4),
                      Row(
                        children: [
                          Icon(
                            LucideIcons.calendarRange,
                            size: AppSize.icon_12,
                            color: colors.textOnInkMuted,
                          ),
                          const SizedBox(width: AppSize.space_4),
                          Flexible(
                            child: Text(
                              l10n.dateRange(
                                AppDateFormat.display(budget.startDate),
                                AppDateFormat.display(budget.endDate),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: mutedStyle,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Semantics(
                  button: true,
                  label: l10n.budgetSettings,
                  excludeSemantics: true,
                  child: InkResponse(
                    onTap: () => context.pushNamed(AppRouter.budgetName),
                    radius: AppSize.height_24,
                    child: SizedBox.square(
                      dimension: AppSize.height_48,
                      child: Align(
                        alignment: Alignment.topRight,
                        child: Icon(
                          LucideIcons.settings,
                          size: AppSize.icon_20,
                          color: colors.textOnInkMuted,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            // The pot shows how the budget is going: full, running low or
            // tipped over.
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.todaysAllowance, style: mutedStyle),
                      const SizedBox(height: AppSize.space_4),
                      FittedBox(
                        alignment: Alignment.centerLeft,
                        fit: BoxFit.scaleDown,
                        child: Text(
                          MoneyFormat.rounded(summary.dailyAllowanceMinor),
                          maxLines: 1,
                          style: AppFontStyles.appFont(
                            fontSize: AppSize.fontSize_36,
                            fontWeight: FontWeight.w500,
                            color: colors.textOnInk,
                            height: AppSize.lineHeight_tight,
                          ).copyWith(fontFeatures: _tabular),
                        ),
                      ),
                      if (budget.amountMinor > 0) ...[
                        const SizedBox(height: AppSize.space_8),
                        CommonChip(
                          label: summary.isOverToday
                              ? l10n.overBudget
                              : l10n.underBudget,
                          variant: summary.isOverToday
                              ? CommonChipVariant.negative
                              : CommonChipVariant.positive,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AppSize.space_8),
                SizedBox.square(
                  dimension: AppSize.height_112,
                  child: CommonIllustration(
                    asset: switch (summary.mood) {
                      BudgetMood.happy => AppAssets.budgetHappy,
                      BudgetMood.watchful => AppAssets.budgetWatchful,
                      BudgetMood.over => AppAssets.budgetOver,
                    },
                    fallbackSize: AppSize.height_48,
                    alignment: Alignment.bottomCenter,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSize.space_16),
            CommonProgressBar(
              percent: summary.progressPercent.toDouble(),
              isOnInk: true,
            ),
            const SizedBox(height: AppSize.space_16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.amountOfLimit(
                      MoneyFormat.rounded(summary.spentMinor),
                      MoneyFormat.rounded(budget.amountMinor),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: mutedStyle,
                  ),
                ),
                Text(l10n.daysLeft(summary.daysRemaining), style: mutedStyle),
              ],
            ),
            if (onTap != null) ...[
              const SizedBox(height: AppSize.space_12),
              const Divider(
                height: AppSize.height_1,
                thickness: AppSize.border_1,
                color: AppColors.white10,
              ),
              const SizedBox(height: AppSize.space_12),
              Row(
                children: [
                  // Filter state shows in the hint's brightness, not in
                  // a colored border around the card.
                  Icon(
                    LucideIcons.listFilter,
                    size: AppSize.icon_12,
                    color: isFiltering
                        ? colors.textOnInk
                        : colors.textOnInkMuted,
                  ),
                  const SizedBox(width: AppSize.space_8),
                  Expanded(
                    child: Text(
                      isFiltering
                          ? l10n.budgetTapToShowAll
                          : l10n.budgetTapToFilter,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppFontStyles.appFont(
                        fontSize: AppSize.fontSize_12,
                        color: isFiltering
                            ? colors.textOnInk
                            : colors.textOnInkMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

const _tabular = [FontFeature.tabularFigures()];
