import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:flutter_app/core/database/app_database.dart';
import 'package:flutter_app/core/database/daos/expenses_dao.dart';
import 'package:flutter_app/core/database/daos/groups_dao.dart';
import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/entities/category_entity.dart';
import 'package:flutter_app/core/domain/entities/expense_entity.dart';
import 'package:flutter_app/core/domain/entities/group_entity.dart';
import 'package:flutter_app/core/domain/entities/person_ref.dart';
import 'package:flutter_app/core/domain/entities/sync_state.dart';
import 'package:flutter_app/core/sync/sync_operation.dart';
import 'package:flutter_app/features/ledger/data/models/category_model.dart';
import 'package:flutter_app/features/ledger/data/models/expense_model.dart';
import 'package:flutter_app/features/ledger/data/models/group_model.dart';
import 'package:flutter_app/features/ledger/domain/entities/expense_draft.dart';

/// Drift access for expenses, groups, categories and their queued writes.
abstract interface class LedgerLocalDataSource {
  Stream<List<ExpenseEntity>> watchExpenses();

  Stream<List<CategoryEntity>> watchCategories();

  Stream<List<GroupEntity>> watchGroups();

  Future<T> transaction<T>(Future<T> Function() action);

  Future<ExpenseRow?> findExpense(String id);

  Future<List<ExpenseSplitRow>> splitsOf(String expenseId);

  /// Saves [draft] as the content of row [id].
  Future<void> putExpense({
    required String id,
    required ExpenseDraft draft,
    required SyncState state,
    required DateTime createdAt,
    required DateTime updatedAt,
    String? serverId,
  });

  Future<void> setExpenseState(
    String id,
    SyncState state, {
    String? error,
    bool? isDeleted,
    DateTime? updatedAt,
  });

  Future<void> linkExpense(String id, String serverId);

  /// Gives the local splits of [expenseId] the server's split IDs (matched
  /// by user), leaving their content alone.
  Future<void> adoptServerSplitIds(String expenseId, ExpenseModel model);

  Future<void> deleteExpense(String id);

  Future<void> setSplitPaid({
    required String expenseId,
    required String userId,
    required bool isPaid,
  });

  Future<void> setShareInBudget({
    required String expenseId,
    required String userId,
    required bool includeInBudget,
  });

  /// Stores the server's copy on row [localId] (or a new row).
  Future<void> storeServerExpense(ExpenseModel model, {String? localId});

  Future<Set<String>> linkedExpenseServerIds();

  Future<SplitGroupRow?> findGroup(String id);

  Future<void> putGroup({
    required String id,
    required String name,
    required String? description,
    required DateTime createdAt,
    required List<GroupMemberDraft> members,
  });

  Future<void> putPendingMember(String groupId, PersonRef person);

  Future<void> confirmMember(String groupId, String userId);

  Future<void> removeMember(String groupId, String userId);

  Future<void> setGroupState(
    String id,
    SyncState state, {
    String? error,
    bool? isDeleted,
    bool? simplifyDebts,
  });

  Future<void> linkGroup(String id, String serverId);

  /// Removes the group; its expenses stay, without a group.
  Future<void> deleteGroup(String id);

  Future<void> storeServerGroup(GroupModel model, {String? localId});

  Future<Set<String>> linkedGroupServerIds();

  /// Replaces the cache with the server's data (pending rows are kept).
  /// See [ExpensesDao.replaceFromServer] for [serverIds] and the result.
  Future<bool> replaceAll({
    required List<ExpenseModel> expenses,
    required List<GroupModel> groups,
    required List<CategoryModel> categories,
    Set<String>? serverIds,
  });

  /// What to send as `since` on the next refresh; empty asks for everything.
  Future<String> readSince();

  Future<void> saveCursor(String cursor, {required bool wasFull});

  Future<int> enqueue({
    required SyncOperation operation,
    required String entityId,
    Map<String, Object?> payload = const {},
    DateTime? baseUpdatedAt,
  });

  Future<List<SyncQueueRow>> queuedFor(String entityId);

  Future<void> updateQueuedPayload(int itemId, Map<String, Object?> payload);

  Future<void> removeQueued(int itemId);
}

/// A member of a group being created on the phone.
final class GroupMemberDraft {
  const GroupMemberDraft({required this.person, required this.isAdmin});

  final PersonRef person;
  final bool isAdmin;
}

class LedgerLocalDataSourceImpl implements LedgerLocalDataSource {
  const LedgerLocalDataSourceImpl(this._db);

  final AppDatabase _db;

  ExpensesDao get _expenses => _db.expensesDao;

  GroupsDao get _groups => _db.groupsDao;

  @override
  Stream<List<ExpenseEntity>> watchExpenses() => _expenses.watchAll().map(
    (rows) => List.unmodifiable(rows.map(_toExpense)),
  );

  @override
  Stream<List<CategoryEntity>> watchCategories() =>
      _db.categoriesDao.watchAll().map(
        (rows) => List.unmodifiable(
          rows.map(
            (row) => CategoryEntity(
              id: row.id,
              name: row.name,
              colorHex: row.colorHex,
            ),
          ),
        ),
      );

  @override
  Stream<List<GroupEntity>> watchGroups() =>
      _groups.watchAll().map((rows) => List.unmodifiable(rows.map(_toGroup)));

  @override
  Future<T> transaction<T>(Future<T> Function() action) =>
      _db.transaction(action);

  @override
  Future<ExpenseRow?> findExpense(String id) => _expenses.findById(id);

  @override
  Future<List<ExpenseSplitRow>> splitsOf(String expenseId) =>
      _expenses.splitsOf(expenseId);

  @override
  Future<void> putExpense({
    required String id,
    required ExpenseDraft draft,
    required SyncState state,
    required DateTime createdAt,
    required DateTime updatedAt,
    String? serverId,
  }) async {
    final existingSplits = await _expenses.splitsOf(id);
    final splitIds = {
      for (final split in existingSplits) split.userId: split.id,
    };
    await _expenses.putLocal(
      ExpensesCompanion.insert(
        id: id,
        serverId: Value(serverId),
        amountMinor: draft.amountMinor,
        currencyCode: draft.currency,
        description: draft.description.trim(),
        note: Value(_blankToNull(draft.note)),
        type: draft.type.value,
        isSettlement: draft.isSettlement,
        includeInBudget:
            draft.type == ExpenseType.split || draft.includeInBudget,
        expenseDate: draft.expenseDate.utcMidnight,
        createdAt: createdAt,
        updatedAt: updatedAt,
        payerUserId: draft.payer.id,
        payerName: Value(draft.payer.name),
        payerUsername: Value(draft.payer.username),
        categoryId: Value(draft.categoryId),
        groupId: Value(draft.groupId),
        syncStatus: Value(state.value),
        syncError: const Value(null),
        isDeleted: const Value(false),
      ),
      [
        for (final split in draft.splits)
          ExpenseSplitsCompanion.insert(
            id: splitIds[split.person.id] ?? '$id-${split.person.id}',
            expenseId: id,
            userId: split.person.id,
            userName: Value(split.person.name),
            username: Value(split.person.username),
            amountMinor: split.amountMinor,
            splitType: split.splitType.value,
            percentageBasisPoints: Value(split.percentageBasisPoints),
            isPaid: split.isPaid,
            includeInBudget: Value(split.includeInBudget),
          ),
      ],
    );
  }

  @override
  Future<void> setExpenseState(
    String id,
    SyncState state, {
    String? error,
    bool? isDeleted,
    DateTime? updatedAt,
  }) => _expenses.updateRow(
    id,
    ExpensesCompanion(
      syncStatus: Value(state.value),
      syncError: Value(error),
      isDeleted: Value.absentIfNull(isDeleted),
      updatedAt: Value.absentIfNull(updatedAt),
    ),
  );

  @override
  Future<void> linkExpense(String id, String serverId) =>
      _expenses.updateRow(id, ExpensesCompanion(serverId: Value(serverId)));

  @override
  Future<void> adoptServerSplitIds(String expenseId, ExpenseModel model) =>
      _db.transaction(() async {
        for (final split in model.splits) {
          await (_db.update(_db.expenseSplits)..where(
                (row) =>
                    row.expenseId.equals(expenseId) &
                    row.userId.equals(split.user.id),
              ))
              .write(ExpenseSplitsCompanion(id: Value(split.id)));
        }
      });

  @override
  Future<void> deleteExpense(String id) => _expenses.deleteRow(id);

  @override
  Future<void> setSplitPaid({
    required String expenseId,
    required String userId,
    required bool isPaid,
  }) async {
    for (final split in await _expenses.splitsOf(expenseId)) {
      if (split.userId == userId) {
        await (_db.update(_db.expenseSplits)
              ..where((row) => row.id.equals(split.id)))
            .write(ExpenseSplitsCompanion(isPaid: Value(isPaid)));
      }
    }
  }

  @override
  Future<void> setShareInBudget({
    required String expenseId,
    required String userId,
    required bool includeInBudget,
  }) =>
      (_db.update(_db.expenseSplits)..where(
            (row) =>
                row.expenseId.equals(expenseId) & row.userId.equals(userId),
          ))
          .write(
            ExpenseSplitsCompanion(includeInBudget: Value(includeInBudget)),
          );

  @override
  Future<void> storeServerExpense(ExpenseModel model, {String? localId}) async {
    final groupId = await _localGroupId(model.groupId);
    await _expenses.storeServerCopy(
      model.toRecord(localGroupId: groupId),
      localId: localId,
    );
  }

  @override
  Future<Set<String>> linkedExpenseServerIds() => _expenses.linkedServerIds();

  @override
  Future<SplitGroupRow?> findGroup(String id) => _groups.findById(id);

  @override
  Future<void> putGroup({
    required String id,
    required String name,
    required String? description,
    required DateTime createdAt,
    required List<GroupMemberDraft> members,
  }) => _groups.putLocal(
    SplitGroupsCompanion.insert(
      id: id,
      name: name.trim(),
      description: Value(_blankToNull(description)),
      simplifyDebts: true,
      createdAt: createdAt,
      syncStatus: Value(SyncState.pendingCreate.value),
    ),
    [
      for (final member in members)
        GroupMembersCompanion.insert(
          groupId: id,
          userId: member.person.id,
          role: (member.isAdmin ? GroupRole.admin : GroupRole.member).value,
          joinedAt: createdAt,
          userName: Value(member.person.name),
          username: Value(member.person.username),
          isPending: const Value(true),
        ),
    ],
  );

  @override
  Future<void> putPendingMember(String groupId, PersonRef person) =>
      _groups.putMember(
        GroupMembersCompanion.insert(
          groupId: groupId,
          userId: person.id,
          role: GroupRole.member.value,
          joinedAt: DateTime.now().toUtc(),
          userName: Value(person.name),
          username: Value(person.username),
          isPending: const Value(true),
        ),
      );

  @override
  Future<void> confirmMember(String groupId, String userId) =>
      (_db.update(_db.groupMembers)..where(
            (row) => row.groupId.equals(groupId) & row.userId.equals(userId),
          ))
          .write(const GroupMembersCompanion(isPending: Value(false)));

  @override
  Future<void> removeMember(String groupId, String userId) =>
      _groups.deleteMember(groupId, userId);

  @override
  Future<void> setGroupState(
    String id,
    SyncState state, {
    String? error,
    bool? isDeleted,
    bool? simplifyDebts,
  }) => _groups.updateGroup(
    id,
    SplitGroupsCompanion(
      syncStatus: Value(state.value),
      syncError: Value(error),
      isDeleted: Value.absentIfNull(isDeleted),
      simplifyDebts: Value.absentIfNull(simplifyDebts),
    ),
  );

  @override
  Future<void> linkGroup(String id, String serverId) =>
      _groups.updateGroup(id, SplitGroupsCompanion(serverId: Value(serverId)));

  @override
  Future<void> deleteGroup(String id) => _db.transaction(() async {
    await _expenses.clearGroup(id);
    await _groups.deleteGroup(id);
  });

  @override
  Future<void> storeServerGroup(GroupModel model, {String? localId}) =>
      _groups.storeServerCopy(model.toRecord(), localId: localId);

  @override
  Future<Set<String>> linkedGroupServerIds() => _groups.linkedServerIds();

  @override
  Future<bool> replaceAll({
    required List<ExpenseModel> expenses,
    required List<GroupModel> groups,
    required List<CategoryModel> categories,
    Set<String>? serverIds,
  }) => _db.transaction(() async {
    await _db.categoriesDao.replaceAll([
      for (final category in categories) category.toCompanion(),
    ]);
    await _groups.replaceFromServer([
      for (final group in groups) group.toRecord(),
    ]);
    final groupIds = await _groupIdMap();
    return _expenses.replaceFromServer([
      for (final expense in expenses)
        expense.toRecord(
          localGroupId: expense.groupId == null
              ? null
              : groupIds[expense.groupId] ?? expense.groupId,
        ),
    ], serverIds: serverIds);
  });

  // The cursor lives with the records it describes, so logging out drops both.
  static const String _cursorKey = '${AppDatabase.userSettingPrefix}cursor';
  static const String _fullAtKey = '${AppDatabase.userSettingPrefix}fullAt';

  /// A full download still happens this often, in case a change was missed.
  static const Duration _fullEvery = Duration(days: 1);

  @override
  Future<String> readSince() async {
    final cursor = await _db.appSettingsDao.readValue(_cursorKey);
    final fullAt = DateTime.tryParse(
      await _db.appSettingsDao.readValue(_fullAtKey) ?? '',
    );
    if (cursor == null ||
        fullAt == null ||
        DateTime.now().toUtc().difference(fullAt) > _fullEvery) {
      return '';
    }
    return cursor;
  }

  @override
  Future<void> saveCursor(String cursor, {required bool wasFull}) =>
      _db.transaction(() async {
        await _db.appSettingsDao.writeValue(_cursorKey, cursor);
        if (wasFull) {
          await _db.appSettingsDao.writeValue(
            _fullAtKey,
            DateTime.now().toUtc().toIso8601String(),
          );
        }
      });

  @override
  Future<int> enqueue({
    required SyncOperation operation,
    required String entityId,
    Map<String, Object?> payload = const {},
    DateTime? baseUpdatedAt,
  }) => _db.syncQueueDao.enqueue(
    SyncQueueCompanion.insert(
      operation: operation.value,
      entityId: entityId,
      payloadJson: Value(jsonEncode(payload)),
      baseUpdatedAt: Value(baseUpdatedAt),
      createdAt: DateTime.now().toUtc(),
    ),
  );

  @override
  Future<List<SyncQueueRow>> queuedFor(String entityId) =>
      _db.syncQueueDao.forEntity(entityId);

  @override
  Future<void> updateQueuedPayload(int itemId, Map<String, Object?> payload) =>
      _db.syncQueueDao.updateItem(
        itemId,
        SyncQueueCompanion(payloadJson: Value(jsonEncode(payload))),
      );

  @override
  Future<void> removeQueued(int itemId) => _db.syncQueueDao.remove(itemId);

  /// Server group ID → local row ID.
  Future<Map<String, String>> _groupIdMap() async {
    final rows = await _db.select(_db.splitGroups).get();
    return {for (final row in rows) ?row.serverId: row.id};
  }

  Future<String?> _localGroupId(String? serverGroupId) async {
    if (serverGroupId == null) {
      return null;
    }
    final row = await _groups.findByServerId(serverGroupId);
    return row?.id ?? serverGroupId;
  }

  static String? _blankToNull(String? value) {
    final text = value?.trim() ?? '';
    return text.isEmpty ? null : text;
  }

  static ExpenseEntity _toExpense(ExpenseWithSplits row) {
    final expense = row.expense;
    return ExpenseEntity(
      id: expense.id,
      serverId: expense.serverId,
      amountMinor: expense.amountMinor,
      currency: expense.currencyCode,
      description: expense.description,
      note: expense.note,
      type: ExpenseType.fromString(expense.type),
      isSettlement: expense.isSettlement,
      includeInBudget: expense.includeInBudget,
      expenseDate: CalendarDate.fromUtc(expense.expenseDate),
      createdAt: expense.createdAt,
      updatedAt: expense.updatedAt,
      payer: PersonRef(
        id: expense.payerUserId,
        name: expense.payerName,
        username: expense.payerUsername,
      ),
      categoryId: expense.categoryId,
      groupId: expense.groupId,
      splits: List.unmodifiable([
        for (final split in row.splits)
          ExpenseSplitEntity(
            id: split.id,
            person: PersonRef(
              id: split.userId,
              name: split.userName,
              username: split.username,
            ),
            amountMinor: split.amountMinor,
            splitType: SplitType.fromString(split.splitType),
            isPaid: split.isPaid,
            includeInBudget: split.includeInBudget,
            percentageBasisPoints: split.percentageBasisPoints,
          ),
      ]),
      syncState: SyncState.fromString(expense.syncStatus),
      syncError: expense.syncError,
    );
  }

  static GroupEntity _toGroup(GroupWithMembers row) => GroupEntity(
    id: row.group.id,
    serverId: row.group.serverId,
    name: row.group.name,
    description: row.group.description,
    simplifyDebts: row.group.simplifyDebts,
    createdAt: row.group.createdAt,
    members: List.unmodifiable([
      for (final member in row.members)
        GroupMemberEntity(
          person: PersonRef(
            id: member.userId,
            name: member.userName,
            username: member.username,
          ),
          role: GroupRole.fromString(member.role),
          joinedAt: member.joinedAt,
        ),
    ]),
    syncState: SyncState.fromString(row.group.syncStatus),
    syncError: row.group.syncError,
  );
}
