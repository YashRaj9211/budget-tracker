import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/entities/budget_entity.dart';
import 'package:flutter_app/core/error/result.dart';

abstract interface class BudgetRepository {
  /// Newest start first.
  Stream<List<BudgetEntity>> watchBudgets();

  Future<Result<void>> refresh();

  /// Creates a budget, or replaces budget [id].
  Future<Result<void>> saveBudget({
    required int amountMinor,
    required CalendarDate startDate,
    required CalendarDate endDate,
    required int alertThreshold,
    String? id,
  });

  Future<Result<void>> deleteBudget(String id);

  Future<Result<void>> discardChange(String id);
}
