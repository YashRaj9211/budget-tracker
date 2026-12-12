import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/utils/date_format.dart';
import 'package:flutter_app/core/utils/money_format.dart';

/// `TransactionsHeader.tsx`: day number, weekday and the day's totals over a
/// list of transaction cards. Totals of zero are hidden.
class CommonTransactionDayHeader extends StatelessWidget {
  const CommonTransactionDayHeader({
    super.key,
    required this.date,
    this.incomeMinor = 0,
    this.expenseMinor = 0,
    this.showMonth = false,
  });

  final CalendarDate date;
  final int incomeMinor;
  final int expenseMinor;

  /// Adds `· Dec 2026` after the weekday, for lists that span months.
  final bool showMonth;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSize.padding_4),
      child: Row(
        children: [
          Text(
            date.day.toString(),
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_15,
              fontWeight: FontWeight.w500,
              color: colors.text,
            ),
          ),
          const SizedBox(width: AppSize.space_8),
          Expanded(
            child: Text(
              showMonth
                  ? '${AppDateFormat.dayName(date)} · ${AppDateFormat.monthYearShort(date.yearMonth)}'
                  : AppDateFormat.dayName(date),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_12,
                color: colors.textMuted,
              ),
            ),
          ),
          if (incomeMinor > 0)
            _Total(
              text: MoneyFormat.signed(incomeMinor, positive: true),
              foreground: colors.mintDeep,
              background: colors.mint.withValues(alpha: AppSize.opacity_30),
            ),
          if (incomeMinor > 0 && expenseMinor > 0)
            const SizedBox(width: AppSize.space_8),
          if (expenseMinor > 0)
            _Total(
              text: MoneyFormat.signed(expenseMinor, positive: false),
              foreground: colors.text,
              background: colors.surface,
            ),
        ],
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({
    required this.text,
    required this.foreground,
    required this.background,
  });

  final String text;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSize.padding_10,
        vertical: AppSize.padding_2,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppSize.radius_full),
      ),
      child: Text(
        text,
        maxLines: 1,
        style: AppFontStyles.appFont(
          fontSize: AppSize.fontSize_12,
          fontWeight: FontWeight.w500,
          color: foreground,
        ),
      ),
    );
  }
}
