import 'package:flutter_app/core/domain/category_suggestion.dart';
import 'package:flutter_app/core/domain/entities/expense_entity.dart';
import 'package:flutter_app/core/domain/money.dart';
import 'package:flutter_app/core/error/failures.dart';
import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/ledger/domain/entities/expense_draft.dart';
import 'package:flutter_app/features/ledger/domain/repositories/ledger_repository.dart';

/// Adds a record, or replaces record [id]. The description is optional in
/// the form but required by the server: a blank one becomes the category
/// name, or "Income".
class SaveExpenseUseCase {
  const SaveExpenseUseCase(this._repository);

  final LedgerRepository _repository;

  /// Returns the record's local ID.
  Future<Result<String>> call(
    ExpenseDraft draft, {
    String? id,
    String? categoryName,
  }) async {
    if (draft.amountMinor <= 0 || draft.amountMinor > Money.maxPaise) {
      return const Failed(
        ValidationFailure(reason: ValidationReason.amountInvalid),
      );
    }
    final description = draft.description.trim();
    final category = categoryName?.trim() ?? '';
    final fallback = draft.type == ExpenseType.income
        ? CategorySuggestion.income
        : (category.isEmpty ? CategorySuggestion.other : category);
    final complete = ExpenseDraft(
      type: draft.type,
      amountMinor: draft.amountMinor,
      currency: draft.currency,
      description: description.isEmpty ? fallback : description,
      note: draft.note,
      categoryId: draft.categoryId,
      expenseDate: draft.expenseDate,
      groupId: draft.groupId,
      includeInBudget: draft.includeInBudget,
      isSettlement: draft.isSettlement,
      payer: draft.payer,
      splits: draft.splits,
    );
    if (id == null) {
      return _repository.addExpense(complete);
    }
    final result = await _repository.updateExpense(id, complete);
    return result.fold(Failed.new, (_) => Success(id));
  }
}
