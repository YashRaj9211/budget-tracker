import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/money.dart';
import 'package:flutter_app/core/error/failures.dart';
import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/budget/domain/repositories/budget_repository.dart';

class SaveBudgetUseCase {
  const SaveBudgetUseCase(this._repository);

  final BudgetRepository _repository;

  /// [id] is created once when the form opens and reused on retry, so a
  /// repeat updates the same budget.
  Future<Result<void>> call({
    required String id,
    required int amountMinor,
    required CalendarDate startDate,
    required CalendarDate endDate,
    required int alertThreshold,
  }) {
    if (amountMinor <= 0 || amountMinor > Money.maxPaise) {
      return Future.value(
        const Failed(
          ValidationFailure(reason: ValidationReason.budgetLimitInvalid),
        ),
      );
    }
    if (endDate.isBefore(startDate)) {
      return Future.value(
        const Failed(
          ValidationFailure(reason: ValidationReason.budgetDatesInvalid),
        ),
      );
    }
    return _repository.saveBudget(
      id: id,
      amountMinor: amountMinor,
      startDate: startDate,
      endDate: endDate,
      alertThreshold: alertThreshold,
    );
  }
}
