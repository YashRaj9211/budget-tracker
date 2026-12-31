import 'package:flutter_app/core/utils/json_reader.dart';
import 'package:flutter_app/features/ledger/data/models/expense_model.dart';

/// Answer of `GET /expenses?since=`: what changed, and the ids of everything
/// that still exists.
class ExpenseChangesModel {
  const ExpenseChangesModel({required this.expenses, this.ids, this.cursor});

  /// An older server ignores `since` and answers with the plain list.
  factory ExpenseChangesModel.fromResponse(Object? data) {
    if (data is List) {
      return ExpenseChangesModel(expenses: _expensesFrom(data));
    }
    final json = JsonReader.map(data);
    return ExpenseChangesModel(
      expenses: _expensesFrom(json[_expenses]),
      ids: idsFrom(json[idsKey]),
      cursor: json[_cursor] is String ? json[_cursor] as String : null,
    );
  }

  static const String idsKey = 'ids';
  static const String _expenses = 'expenses';
  static const String _cursor = 'cursor';

  static Set<String>? idsFrom(Object? value) =>
      value is List ? value.whereType<String>().toSet() : null;

  static List<ExpenseModel> _expensesFrom(Object? value) =>
      JsonReader.mapList(value).map(ExpenseModel.fromJson).toList();

  final List<ExpenseModel> expenses;

  /// Null when [expenses] is the whole list.
  final Set<String>? ids;

  /// What to send as `since` next time.
  final String? cursor;
}
