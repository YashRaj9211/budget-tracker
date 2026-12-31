import 'dart:async';

import 'package:uuid/uuid.dart';

import 'package:flutter_app/core/database/app_database.dart';
import 'package:flutter_app/core/domain/calendar_date.dart';
import 'package:flutter_app/core/domain/entities/category_entity.dart';
import 'package:flutter_app/core/domain/entities/expense_entity.dart';
import 'package:flutter_app/core/domain/entities/group_entity.dart';
import 'package:flutter_app/core/domain/entities/person_ref.dart';
import 'package:flutter_app/core/domain/entities/sync_state.dart';
import 'package:flutter_app/core/error/failure_mapper.dart';
import 'package:flutter_app/core/error/failures.dart';
import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/core/sync/data_refresher.dart';
import 'package:flutter_app/core/sync/sync_lock.dart';
import 'package:flutter_app/core/sync/sync_operation.dart';
import 'package:flutter_app/core/sync/sync_service.dart';
import 'package:flutter_app/core/utils/app_logger.dart';
import 'package:flutter_app/features/ledger/data/datasources/ledger_local_data_source.dart';
import 'package:flutter_app/features/ledger/data/datasources/ledger_remote_data_source.dart';
import 'package:flutter_app/features/ledger/data/models/expense_model.dart';
import 'package:flutter_app/features/ledger/data/models/expense_request_model.dart';
import 'package:flutter_app/features/ledger/domain/entities/expense_draft.dart';
import 'package:flutter_app/features/ledger/domain/repositories/ledger_repository.dart';

class LedgerRepositoryImpl implements LedgerRepository, DataRefresher {
  LedgerRepositoryImpl({
    required this._local,
    required this._remote,
    required this._syncService,
    required this._lock,
    this._uuid = const Uuid(),
  });

  final LedgerLocalDataSource _local;
  final LedgerRemoteDataSource _remote;
  final SyncService _syncService;
  final SyncLock _lock;
  final Uuid _uuid;

  static const String localPrefix = 'local-';

  @override
  Stream<List<ExpenseEntity>> watchExpenses() => _local.watchExpenses();

  @override
  Stream<List<CategoryEntity>> watchCategories() => _local.watchCategories();

  @override
  Stream<List<GroupEntity>> watchGroups() => _local.watchGroups();

  @override
  Future<Result<void>> refresh() => _guard(refreshFromServer);

  /// Pushes pending writes first, so the server copy includes them.
  @override
  Future<void> refreshFromServer() async {
    await _syncService.requestSync();
    await _lock.run(() async {
      final since = await _local.readSince();
      final (changes, overview, categories) = await (
        _remote.fetchExpenseChanges(since),
        _remote.fetchOverview(since: since),
        _remote.fetchCategories(),
      ).wait;
      final byId = <String, ExpenseModel>{
        for (final expense in overview.expenses) expense.id: expense,
        for (final expense in changes.expenses) expense.id: expense,
      };
      final ownIds = changes.ids;
      final groupExpenseIds = overview.ids;
      final storedAll = await _local.replaceAll(
        expenses: byId.values.toList(),
        groups: overview.groups,
        categories: categories,
        serverIds: ownIds == null || groupExpenseIds == null
            ? null
            : {...ownIds, ...groupExpenseIds},
      );
      final cursor = changes.cursor;
      if (storedAll && cursor != null) {
        await _local.saveCursor(cursor, wasFull: since.isEmpty);
      }
    });
  }

  @override
  Future<Result<String>> addExpense(ExpenseDraft draft) => _write(() async {
    final id = _newLocalId();
    final now = DateTime.now().toUtc();
    await _local.transaction(() async {
      await _local.putExpense(
        id: id,
        draft: draft,
        state: SyncState.pendingCreate,
        createdAt: now,
        updatedAt: now,
      );
      await _local.enqueue(
        operation: SyncOperation.createExpense,
        entityId: id,
        payload: ExpenseRequestModel.fromDraft(draft).json,
      );
    });
    return id;
  });

  @override
  Future<Result<void>> updateExpense(String id, ExpenseDraft draft) =>
      _write(() async {
        final row = await _requireExpense(id);
        final payload = ExpenseRequestModel.fromDraft(draft).json;
        await _local.transaction(() async {
          final queued = await _local.queuedFor(id);
          // The edit carries the budget choice, so an older one must not be
          // sent after it.
          final choice = _unsent(queued, SyncOperation.setShareInBudget);
          if (choice != null) {
            await _local.removeQueued(choice.id);
          }
          final serverId = row.serverId;
          if (serverId == null) {
            await _saveUnsyncedCreate(id, queued, payload);
          } else {
            final pendingUpdate = _unsent(queued, SyncOperation.updateExpense);
            if (pendingUpdate != null) {
              await _local.updateQueuedPayload(pendingUpdate.id, payload);
            } else {
              await _local.enqueue(
                operation: SyncOperation.updateExpense,
                entityId: id,
                payload: payload,
                baseUpdatedAt: row.updatedAt,
              );
            }
          }
          await _local.putExpense(
            id: id,
            draft: draft,
            state: serverId == null
                ? SyncState.pendingCreate
                : SyncState.pendingUpdate,
            createdAt: row.createdAt,
            updatedAt: row.updatedAt,
            serverId: serverId,
          );
        });
      });

  /// Edits a record the server does not have yet: changes the queued create
  /// if it was never sent, otherwise queues a new create or an update.
  Future<void> _saveUnsyncedCreate(
    String id,
    List<SyncQueueRow> queued,
    Map<String, Object?> payload,
  ) async {
    final create = _find(queued, SyncOperation.createExpense);
    if (create == null) {
      await _local.enqueue(
        operation: SyncOperation.createExpense,
        entityId: id,
        payload: payload,
      );
    } else if (_isUnsent(create)) {
      await _local.updateQueuedPayload(create.id, payload);
    } else {
      await _local.enqueue(
        operation: SyncOperation.updateExpense,
        entityId: id,
        payload: payload,
      );
    }
  }

  @override
  Future<Result<void>> deleteExpense(String id) => _write(() async {
    final row = await _requireExpense(id);
    await _local.transaction(() async {
      final queued = await _local.queuedFor(id);
      final create = _find(queued, SyncOperation.createExpense);
      final neverReachedServer =
          row.serverId == null && (create == null || _isUnsent(create));
      if (neverReachedServer) {
        for (final item in queued) {
          await _local.removeQueued(item.id);
        }
        await _local.deleteExpense(id);
        return;
      }
      for (final item in queued) {
        if (item.operation != SyncOperation.createExpense.value &&
            _isUnsent(item)) {
          await _local.removeQueued(item.id);
        }
      }
      await _local.enqueue(
        operation: SyncOperation.deleteExpense,
        entityId: id,
      );
      await _local.setExpenseState(
        id,
        SyncState.pendingDelete,
        isDeleted: true,
      );
    });
  });

  @override
  Future<Result<void>> settleShare({
    required String expenseId,
    required String userId,
  }) => _write(() async {
    final row = await _requireExpense(expenseId);
    await _local.transaction(() async {
      await _local.setSplitPaid(
        expenseId: expenseId,
        userId: userId,
        isPaid: true,
      );
      await _local.enqueue(
        operation: SyncOperation.settleShare,
        entityId: expenseId,
        payload: {LedgerPayload.userId: userId},
      );
      if (SyncState.fromString(row.syncStatus) == SyncState.synced) {
        await _local.setExpenseState(expenseId, SyncState.pendingUpdate);
      }
    });
  });

  @override
  Future<Result<void>> setShareInBudget({
    required String expenseId,
    required String userId,
    required bool includeInBudget,
  }) => _write(() async {
    final row = await _requireExpense(expenseId);
    await _local.transaction(() async {
      await _local.setShareInBudget(
        expenseId: expenseId,
        userId: userId,
        includeInBudget: includeInBudget,
      );
      final payload = <String, Object?>{
        LedgerPayload.userId: userId,
        LedgerPayload.value: includeInBudget,
      };
      final earlier = _unsent(
        await _local.queuedFor(expenseId),
        SyncOperation.setShareInBudget,
      );
      // Only the last choice matters. It goes to the end of the queue, after
      // any edit of the bill that still carries the old one.
      if (earlier != null) {
        await _local.removeQueued(earlier.id);
      }
      await _local.enqueue(
        operation: SyncOperation.setShareInBudget,
        entityId: expenseId,
        payload: payload,
      );
      if (SyncState.fromString(row.syncStatus) == SyncState.synced) {
        await _local.setExpenseState(expenseId, SyncState.pendingUpdate);
      }
    });
  });

  @override
  Future<Result<void>> discardExpenseChange(String id) => _guard(() async {
    final row = await _requireExpense(id);
    final serverId = row.serverId;
    if (serverId == null) {
      await _removeQueued(id);
      await _local.deleteExpense(id);
      return;
    }
    final server = await _remote.fetchExpenses();
    await _lock.run(() async {
      await _removeQueued(id);
      final copy = server.where((expense) => expense.id == serverId);
      if (copy.isEmpty) {
        await _local.deleteExpense(id);
      } else {
        await _local.storeServerExpense(copy.first, localId: id);
      }
    });
  });

  @override
  Future<Result<void>> keepMyExpenseChange(String id) => _write(() async {
    final row = await _requireExpense(id);
    final splits = await _local.splitsOf(id);
    final draft = _draftFromRow(row, splits);
    await _local.transaction(() async {
      await _local.enqueue(
        operation: SyncOperation.updateExpense,
        entityId: id,
        payload: ExpenseRequestModel.fromDraft(draft).json,
        baseUpdatedAt: row.updatedAt,
      );
      await _local.setExpenseState(id, SyncState.pendingUpdate);
    });
  });

  @override
  Future<Result<String>> createGroup({
    required String name,
    required String? description,
    required PersonRef me,
    required List<PersonRef> members,
  }) => _write(() async {
    final id = _newLocalId();
    final others = members.where((person) => person.id != me.id).toList();
    final note = description?.trim() ?? '';
    await _local.transaction(() async {
      await _local.putGroup(
        id: id,
        name: name,
        description: note.isEmpty ? null : note,
        createdAt: DateTime.now().toUtc(),
        members: [
          GroupMemberDraft(person: me, isAdmin: true),
          for (final person in others)
            GroupMemberDraft(person: person, isAdmin: false),
        ],
      );
      await _local.enqueue(
        operation: SyncOperation.createGroup,
        entityId: id,
        payload: {
          LedgerPayload.name: name.trim(),
          LedgerPayload.description: ?(note.isEmpty ? null : note),
          LedgerPayload.memberIds: [for (final person in others) person.id],
        },
      );
    });
    return id;
  });

  @override
  Future<Result<void>> addGroupMember({
    required String groupId,
    required PersonRef person,
  }) => _write(() async {
    await _requireGroup(groupId);
    await _local.transaction(() async {
      await _local.putPendingMember(groupId, person);
      await _local.enqueue(
        operation: SyncOperation.addGroupMember,
        entityId: groupId,
        payload: {LedgerPayload.userId: person.id},
      );
    });
  });

  @override
  Future<Result<void>> setSimplifyDebts({
    required String groupId,
    required bool simplify,
  }) => _write(() async {
    final row = await _requireGroup(groupId);
    await _local.transaction(() async {
      final queued = await _local.queuedFor(groupId);
      final earlier = _unsent(queued, SyncOperation.setSimplifyDebts);
      if (earlier != null) {
        await _local.removeQueued(earlier.id);
      }
      await _local.enqueue(
        operation: SyncOperation.setSimplifyDebts,
        entityId: groupId,
        payload: {LedgerPayload.value: simplify},
      );
      await _local.setGroupState(
        groupId,
        row.serverId == null
            ? SyncState.pendingCreate
            : SyncState.pendingUpdate,
        simplifyDebts: simplify,
      );
    });
  });

  @override
  Future<Result<void>> leaveGroup(String groupId) =>
      _removeGroup(groupId, SyncOperation.leaveGroup);

  @override
  Future<Result<void>> deleteGroup(String groupId) =>
      _removeGroup(groupId, SyncOperation.deleteGroup);

  Future<Result<void>> _removeGroup(String groupId, SyncOperation operation) =>
      _write(() async {
        final row = await _requireGroup(groupId);
        await _local.transaction(() async {
          final queued = await _local.queuedFor(groupId);
          final create = _find(queued, SyncOperation.createGroup);
          if (row.serverId == null && (create == null || _isUnsent(create))) {
            for (final item in queued) {
              await _local.removeQueued(item.id);
            }
            await _local.deleteGroup(groupId);
            return;
          }
          await _local.enqueue(operation: operation, entityId: groupId);
          await _local.setGroupState(
            groupId,
            SyncState.pendingDelete,
            isDeleted: true,
          );
        });
      });

  @override
  Future<Result<void>> discardGroupChange(String groupId) => _guard(() async {
    final row = await _requireGroup(groupId);
    final serverId = row.serverId;
    if (serverId == null) {
      await _removeQueued(groupId);
      await _local.deleteGroup(groupId);
      return;
    }
    final overview = await _remote.fetchOverview();
    await _lock.run(() async {
      await _removeQueued(groupId);
      final copy = overview.groups.where((group) => group.id == serverId);
      if (copy.isEmpty) {
        await _local.deleteGroup(groupId);
      } else {
        await _local.storeServerGroup(copy.first, localId: groupId);
      }
    });
  });

  String _newLocalId() => '$localPrefix${_uuid.v4()}';

  Future<ExpenseRow> _requireExpense(String id) async {
    final row = await _local.findExpense(id);
    if (row == null) {
      throw const _MissingRecord();
    }
    return row;
  }

  Future<SplitGroupRow> _requireGroup(String id) async {
    final row = await _local.findGroup(id);
    if (row == null) {
      throw const _MissingRecord();
    }
    return row;
  }

  Future<void> _removeQueued(String entityId) async {
    for (final item in await _local.queuedFor(entityId)) {
      await _local.removeQueued(item.id);
    }
  }

  static SyncQueueRow? _find(List<SyncQueueRow> queued, SyncOperation op) {
    for (final item in queued) {
      if (item.operation == op.value) {
        return item;
      }
    }
    return null;
  }

  static SyncQueueRow? _unsent(List<SyncQueueRow> queued, SyncOperation op) {
    final item = _find(queued, op);
    return item != null && _isUnsent(item) ? item : null;
  }

  /// Never tried, so the server cannot have it.
  static bool _isUnsent(SyncQueueRow item) =>
      item.attemptCount == 0 && !item.outcomeUnknown;

  static ExpenseDraft _draftFromRow(
    ExpenseRow row,
    List<ExpenseSplitRow> splits,
  ) => ExpenseDraft(
    type: ExpenseType.fromString(row.type),
    amountMinor: row.amountMinor,
    currency: row.currencyCode,
    description: row.description,
    note: row.note,
    categoryId: row.categoryId,
    expenseDate: CalendarDate.fromUtc(row.expenseDate),
    groupId: row.groupId,
    includeInBudget: row.includeInBudget,
    isSettlement: row.isSettlement,
    payer: PersonRef(
      id: row.payerUserId,
      name: row.payerName,
      username: row.payerUsername,
    ),
    splits: [
      for (final split in splits)
        DraftSplit(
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
    ],
  );

  /// A local write, followed by a push in the background.
  Future<Result<T>> _write<T>(Future<T> Function() action) async {
    final result = await _guard(action);
    if (result is Success<T>) {
      unawaited(_syncService.requestSync());
    }
    return result;
  }

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } on _MissingRecord {
      return const Failed(NotFoundFailure());
    } on Object catch (error, stackTrace) {
      AppLogger.error('Ledger operation failed', error, stackTrace);
      return Failed(mapExceptionToFailure(error));
    }
  }
}

/// Keys of queued ledger payloads.
abstract final class LedgerPayload {
  static const String userId = 'userId';
  static const String value = 'value';
  static const String name = 'name';
  static const String description = 'description';
  static const String memberIds = 'memberIds';
}

final class _MissingRecord implements Exception {
  const _MissingRecord();
}
