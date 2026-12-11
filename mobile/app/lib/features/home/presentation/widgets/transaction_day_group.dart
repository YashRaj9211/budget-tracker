import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_card.dart';
import 'package:flutter_app/core/constants/app_font_styles.dart';
import 'package:flutter_app/core/data/entry_preferences_store.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/domain/feed.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
import 'package:flutter_app/core/utils/date_format.dart';
import 'package:flutter_app/core/utils/money_format.dart';
import 'package:flutter_app/features/home/presentation/widgets/transaction_row.dart';

/// One day of the list: `TransactionsHeader.tsx` over a nested white card.
class TransactionDayGroup extends StatelessWidget {
  const TransactionDayGroup({
    super.key,
    required this.day,
    required this.categoryNames,
    this.meta = const {},
    required this.onOpen,
    required this.onDelete,
  });

  final FeedDay day;
  final Map<String, String> categoryNames;
  final Map<String, EntryMeta> meta;
  final ValueChanged<FeedItem> onOpen;
  final ValueChanged<FeedItem> onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DayHeader(day: day),
        const SizedBox(height: AppSize.space_8),
        CommonCard(
          isNested: true,
          padding: const EdgeInsets.all(AppSize.padding_8),
          child: Column(
            children: [
              for (final (index, item) in day.items.indexed) ...[
                if (index > 0)
                  Divider(
                    height: AppSize.height_1,
                    thickness: AppSize.border_1,
                    color: colors.surface,
                  ),
                TransactionRow(
                  key: ValueKey(item.expense.id),
                  item: item,
                  categoryName:
                      categoryNames[item.expense.categoryId] ??
                      meta[item.expense.id]?.category,
                  accountName: meta[item.expense.id]?.account,
                  onDelete: () => onDelete(item),
                  onOpenDetails: () => onOpen(item),
                  onOpenSplit: () => onOpen(item),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.day});

  final FeedDay day;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSize.padding_4),
      child: Row(
        children: [
          Text(
            day.date.day.toString(),
            style: AppFontStyles.appFont(
              fontSize: AppSize.fontSize_15,
              fontWeight: FontWeight.w500,
              color: colors.text,
            ),
          ),
          const SizedBox(width: AppSize.space_8),
          Expanded(
            child: Text(
              AppDateFormat.dayName(day.date),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppFontStyles.appFont(
                fontSize: AppSize.fontSize_12,
                color: colors.textMuted,
              ),
            ),
          ),
          if (day.incomeMinor > 0)
            _Total(
              text: MoneyFormat.signed(day.incomeMinor, positive: true),
              foreground: colors.mintDeep,
              background: colors.mint.withValues(alpha: AppSize.opacity_30),
            ),
          if (day.incomeMinor > 0 && day.expenseMinor > 0)
            const SizedBox(width: AppSize.space_8),
          if (day.expenseMinor > 0)
            _Total(
              text: MoneyFormat.signed(day.expenseMinor, positive: false),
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
