import 'package:flutter_app/core/domain/entities/category_entity.dart';
import 'package:flutter_app/core/domain/entities/expense_entity.dart';
import 'package:flutter_app/core/domain/entities/group_entity.dart';
import 'package:flutter_app/core/domain/entities/person_ref.dart';
import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/ledger/domain/entities/expense_draft.dart';

/// Expenses, categories and groups. Every write is saved on the phone
/// first and pushed to the server by the sync queue.
abstract interface class LedgerRepository {
  Stream<List<ExpenseEntity>> watchExpenses();

  Stream<List<CategoryEntity>> watchCategories();

  Stream<List<GroupEntity>> watchGroups();

  /// Reloads expenses, groups and categories from the server.
  Future<Result<void>> refresh();

  /// Returns the new record's local ID.
  Future<Result<String>> addExpense(ExpenseDraft draft);

  /// Full replacement of a personal or income record.
  Future<Result<void>> updateExpense(String id, ExpenseDraft draft);

  Future<Result<void>> deleteExpense(String id);

  /// Marks [userId]'s share of [expenseId] as paid. Cannot be undone.
  Future<Result<void>> settleShare({
    required String expenseId,
    required String userId,
  });

  /// Counts [userId]'s own share of a split in their budget, or leaves it
  /// out. The bill and everyone else's budget stay as they are.
  Future<Result<void>> setShareInBudget({
    required String expenseId,
    required String userId,
    required bool includeInBudget,
  });

  /// Drops a change the server refused and restores the server's copy.
  Future<Result<void>> discardExpenseChange(String id);

  /// Sends a conflicting edit again over the newer server copy.
  Future<Result<void>> keepMyExpenseChange(String id);

  Future<Result<String>> createGroup({
    required String name,
    required String? description,
    required PersonRef me,
    required List<PersonRef> members,
  });

  Future<Result<void>> addGroupMember({
    required String groupId,
    required PersonRef person,
  });

  Future<Result<void>> setSimplifyDebts({
    required String groupId,
    required bool simplify,
  });

  Future<Result<void>> leaveGroup(String groupId);

  Future<Result<void>> deleteGroup(String groupId);

  Future<Result<void>> discardGroupChange(String groupId);
}
