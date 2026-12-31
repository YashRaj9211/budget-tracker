import 'package:flutter_app/core/domain/entities/expense_entity.dart';
import 'package:flutter_app/core/domain/money.dart';
import 'package:flutter_app/features/ledger/domain/entities/expense_draft.dart';

/// Body of `POST /expenses` and `PUT /expenses/:id`. Queued with the local
/// group ID, which is swapped for the server's just before sending.
class ExpenseRequestModel {
  const ExpenseRequestModel(this.json);

  factory ExpenseRequestModel.fromDraft(ExpenseDraft draft) {
    final isSplit = draft.type == ExpenseType.split;
    final note = draft.note?.trim() ?? '';
    return ExpenseRequestModel({
      _type: draft.type.value,
      _amount: Money.toApiAmount(draft.amountMinor),
      _currency: draft.currency,
      _description: draft.description.trim(),
      _note: ?(note.isEmpty ? null : note),
      _categoryId: ?draft.categoryId,
      _expenseDate: draft.expenseDate.toApiTimestamp(),
      _includeInBudget: isSplit || draft.includeInBudget,
      if (isSplit) ...{
        _isSettlement: draft.isSettlement,
        _groupId: ?draft.groupId,
        _userId: draft.payer.id,
        _splits: [
          for (final split in draft.splits)
            {
              _userId: split.person.id,
              _amount: Money.toApiAmount(split.amountMinor),
              _splitType: split.splitType.value,
              _isPaid: split.isPaid,
              // The server reads it on my own share only.
              _includeInBudget: split.includeInBudget,
              if (split.percentageBasisPoints case final percentage?)
                _percentage: Money.toApiAmount(percentage),
            },
        ],
      },
    });
  }

  static const String _type = 'type';
  static const String _amount = 'amount';
  static const String _currency = 'currency';
  static const String _description = 'description';
  static const String _note = 'note';
  static const String _categoryId = 'categoryId';
  static const String _expenseDate = 'expenseDate';
  static const String _includeInBudget = 'includeInBudget';
  static const String _isSettlement = 'isSettlement';
  static const String _groupId = 'groupId';
  static const String _userId = 'userId';
  static const String _splits = 'splits';
  static const String _splitType = 'splitType';
  static const String _isPaid = 'isPaid';
  static const String _percentage = 'percentage';

  final Map<String, Object?> json;

  String? get groupId => json[_groupId] as String?;

  /// The same body with [serverGroupId] in place of the local group ID.
  Map<String, Object?> withGroup(String? serverGroupId) {
    final body = Map<String, Object?>.of(json)..remove(_groupId);
    if (serverGroupId != null) {
      body[_groupId] = serverGroupId;
    }
    return body;
  }
}
