import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_progress_bar.dart';
import 'package:flutter_app/core/constants/app_colors.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/utils/date_format.dart';
import 'package:flutter_app/core/utils/money_format.dart';
import 'package:flutter_app/features/onboarding/domain/starter_budget.dart';

/// Preview of the Home budget card that waits after sign-up.
class StarterBudgetCard extends StatelessWidget {
  const StarterBudgetCard({super.key, required this.amountMinor});

  final int amountMinor;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = CalendarDate.today();
    final muted = AppFontStyles.appFont(
      fontSize: AppSize.fontSize_12,
      color: AppColors.textOnInkMuted,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.inkLight,
        borderRadius: BorderRadius.circular(AppSize.radius_28),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSize.padding_20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(l10n.todaysAllowance, style: muted),
                const SizedBox(width: AppSize.space_8),
                Expanded(
                  child: Text(
                    l10n.dateRange(
                      AppDateFormat.dayMonth(today),
                      AppDateFormat.dayMonth(StarterBudget.endDate(today)),
                    ),
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSize.space_2),
            Expanded(
              child: FittedBox(
                alignment: Alignment.centerLeft,
                fit: BoxFit.scaleDown,
                child: Text(
                  MoneyFormat.rounded(StarterBudget.perDayMinor(amountMinor)),
                  style: AppFontStyles.appFont(
                    fontSize: AppSize.fontSize_36,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textOnInk,
                    height: AppSize.lineHeight_tight,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSize.space_8),
            const CommonProgressBar(percent: 0, isOnInk: true),
            const SizedBox(height: AppSize.space_10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.amountOfLimit(
                      MoneyFormat.rounded(0),
                      MoneyFormat.rounded(amountMinor),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                ),
                Text(l10n.daysLeft(StarterBudget.days), style: muted),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
