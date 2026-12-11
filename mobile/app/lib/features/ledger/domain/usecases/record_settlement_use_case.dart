import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/entities/expense_entity.dart';
import 'package:flutter_app/core/domain/entities/person_ref.dart';
import 'package:flutter_app/core/domain/money.dart';
import 'package:flutter_app/core/error/failures.dart';
import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/ledger/domain/entities/expense_draft.dart';
import 'package:flutter_app/features/ledger/domain/repositories/ledger_repository.dart';

/// Records a payment made outside the app (no money moves). The server
/// wants a SPLIT paid by [from] with one unpaid split for [to], and real
/// names in the description because everyone sees it.
class RecordSettlementUseCase {
  const RecordSettlementUseCase(this._repository);

  final LedgerRepository _repository;

  static const String _descriptionPrefix = 'Settlement:';
  static const String _paid = 'paid';

  Future<Result<String>> call({
    required PersonRef from,
    required PersonRef to,
    required int amountMinor,
    required CalendarDate date,
    String? groupId,
  }) {
    if (amountMinor <= 0 || amountMinor > Money.maxPaise) {
      return Future.value(
        const Failed(ValidationFailure(reason: ValidationReason.amountInvalid)),
      );
    }
    return _repository.addExpense(
      ExpenseDraft(
        type: ExpenseType.split,
        isSettlement: true,
        amountMinor: amountMinor,
        description:
            '$_descriptionPrefix ${from.displayName} $_paid ${to.displayName}',
        expenseDate: date,
        groupId: groupId,
        payer: from,
        splits: [
          DraftSplit(
            person: to,
            amountMinor: amountMinor,
            splitType: SplitType.equal,
            isPaid: false,
          ),
        ],
      ),
    );
  }
}
