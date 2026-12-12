import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_card.dart';
import 'package:flutter_app/common_components/common_transaction_day_header.dart';
import 'package:flutter_app/core/data/entry_preferences_store.dart';
import 'package:flutter_app/core/constants/app_size.dart';
import 'package:flutter_app/core/domain/feed.dart';
import 'package:flutter_app/core/extensions/context_extensions.dart';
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
        CommonTransactionDayHeader(
          date: day.date,
          incomeMinor: day.incomeMinor,
          expenseMinor: day.expenseMinor,
        ),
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
