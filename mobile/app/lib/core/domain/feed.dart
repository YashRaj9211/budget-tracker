import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/entities/expense_entity.dart';

/// Extra line under a feed row (`04-domain-rules.md`, "Home feed").
enum FeedNote { none, lent, youOwe, settled, notSplit }

/// One row of the Home list. Spending is always the signed-in user's
/// share, never the full bill; money lent is not spending.
final class FeedItem extends Equatable {
  const FeedItem({
    required this.expense,
    required this.amountMinor,
    required this.note,
    required this.isInBudget,
    this.noteAmountMinor = 0,
  });

  final ExpenseEntity expense;

  /// Income amount, or my share of an expense (positive).
  final int amountMinor;
  final FeedNote note;

  /// For [FeedNote.lent]: other people's shares that are not settled yet.
  final int noteAmountMinor;

  /// The user's choice: for a split, the one made for my own share.
  final bool isInBudget;

  bool get isIncome => expense.isIncome;

  /// Expenses, and my shares of splits, count unless switched off.
  bool get countsInBudget => !isIncome && isInBudget;

  CalendarDate get date => expense.expenseDate;

  /// Spending that counts in the budget, in paise.
  int get budgetSpendMinor => countsInBudget ? amountMinor : 0;

  /// Spending (expenses only), in paise.
  int get spendMinor => isIncome ? 0 : amountMinor;

  @override
  List<Object?> get props => [
    expense,
    amountMinor,
    note,
    noteAmountMinor,
    isInBudget,
  ];
}

/// One day of the Home list with its totals.
final class FeedDay extends Equatable {
  const FeedDay({
    required this.date,
    required this.items,
    required this.incomeMinor,
    required this.expenseMinor,
  });

  final CalendarDate date;
  final List<FeedItem> items;
  final int incomeMinor;
  final int expenseMinor;

  @override
  List<Object?> get props => [date, items, incomeMinor, expenseMinor];
}

abstract final class Feed {
  /// Feed items for [me]: settlements and expenses I am not part of are
  /// left out.
  static List<FeedItem> build(List<ExpenseEntity> expenses, String me) {
    final items = <FeedItem>[];
    for (final expense in expenses) {
      if (expense.isSettlement || !expense.involves(me)) {
        continue;
      }
      items.add(_item(expense, me));
    }
    return items;
  }

  static FeedItem _item(ExpenseEntity expense, String me) {
    switch (expense.type) {
      case ExpenseType.income:
      case ExpenseType.personal:
        return FeedItem(
          expense: expense,
          amountMinor: expense.amountMinor,
          note: FeedNote.none,
          isInBudget: expense.includeInBudget,
        );
      case ExpenseType.split:
        final myShare = expense.splitOf(me);
        final myShareMinor = myShare?.amountMinor ?? 0;
        final isInBudget = myShare?.includeInBudget ?? true;
        if (expense.payer.id == me) {
          if (expense.splits.isEmpty) {
            return FeedItem(
              expense: expense,
              amountMinor: 0,
              note: FeedNote.notSplit,
              isInBudget: isInBudget,
            );
          }
          // A share that was paid back is no longer lent.
          final others = expense.splits.where((split) => split.userId != me);
          final lent = others
              .where((split) => !split.isPaid)
              .fold<int>(0, (sum, split) => sum + split.amountMinor);
          return FeedItem(
            expense: expense,
            amountMinor: myShareMinor,
            note: others.isEmpty
                ? FeedNote.none
                : lent > 0
                ? FeedNote.lent
                : FeedNote.settled,
            noteAmountMinor: lent,
            isInBudget: isInBudget,
          );
        }
        return FeedItem(
          expense: expense,
          amountMinor: myShareMinor,
          note: (myShare?.isPaid ?? false) ? FeedNote.settled : FeedNote.youOwe,
          isInBudget: isInBudget,
        );
    }
  }

  /// Newest day first; inside a day, newest `createdAt` first.
  static List<FeedDay> groupByDay(List<FeedItem> items) {
    final byDay = <CalendarDate, List<FeedItem>>{};
    for (final item in items) {
      byDay.putIfAbsent(item.date, () => <FeedItem>[]).add(item);
    }
    final days = byDay.entries.toList()..sort((a, b) => b.key.compareTo(a.key));
    return [
      for (final day in days)
        _day(
          day.key,
          day.value..sort(
            (a, b) => b.expense.createdAt.compareTo(a.expense.createdAt),
          ),
        ),
    ];
  }

  static FeedDay _day(CalendarDate date, List<FeedItem> items) {
    var income = 0;
    var expense = 0;
    for (final item in items) {
      if (item.isIncome) {
        income += item.amountMinor;
      } else {
        expense += item.amountMinor;
      }
    }
    return FeedDay(
      date: date,
      items: List.unmodifiable(items),
      incomeMinor: income,
      expenseMinor: expense,
    );
  }

  static List<FeedItem> inMonth(List<FeedItem> items, YearMonth month) =>
      items.where((item) => month.contains(item.date)).toList();

  static int spent(Iterable<FeedItem> items) =>
      items.fold<int>(0, (sum, item) => sum + item.spendMinor);

  static int income(Iterable<FeedItem> items) => items.fold<int>(
    0,
    (sum, item) => sum + (item.isIncome ? item.amountMinor : 0),
  );
}
