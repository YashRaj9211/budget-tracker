import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/data/entry_preferences_store.dart';
import 'package:flutter_app/core/domain/entities/budget_entity.dart';
import 'package:flutter_app/core/domain/entities/category_entity.dart';
import 'package:flutter_app/core/domain/entities/expense_entity.dart';

/// Everything Home reads from the local database.
final class HomeData extends Equatable {
  const HomeData({
    required this.expenses,
    required this.budgets,
    required this.categories,
    this.meta = const {},
  });

  final List<ExpenseEntity> expenses;
  final List<BudgetEntity> budgets;
  final List<CategoryEntity> categories;

  /// Payment method and phone-made category per record.
  final Map<String, EntryMeta> meta;

  @override
  List<Object?> get props => [expenses, budgets, categories, meta];
}
