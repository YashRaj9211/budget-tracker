import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/domain/entities/budget_entity.dart';
import 'package:flutter_app/core/domain/entities/category_entity.dart';
import 'package:flutter_app/core/domain/entities/expense_entity.dart';

/// Everything Home reads from the local database.
final class HomeData extends Equatable {
  const HomeData({
    required this.expenses,
    required this.budgets,
    required this.categories,
  });

  final List<ExpenseEntity> expenses;
  final List<BudgetEntity> budgets;
  final List<CategoryEntity> categories;

  @override
  List<Object?> get props => [expenses, budgets, categories];
}
