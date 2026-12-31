import 'dart:convert';

import 'package:flutter_app/core/database/app_database.dart';
import 'package:flutter_app/core/domain/entities/group_entity.dart';
import 'package:flutter_app/core/domain/entities/sync_state.dart';
import 'package:flutter_app/core/error/exceptions.dart';
import 'package:flutter_app/core/sync/sync_handler.dart';
import 'package:flutter_app/core/sync/sync_operation.dart';
import 'package:flutter_app/features/ledger/data/datasources/ledger_local_data_source.dart';
import 'package:flutter_app/features/ledger/data/datasources/ledger_remote_data_source.dart';
import 'package:flutter_app/features/ledger/data/models/expense_model.dart';
import 'package:flutter_app/features/ledger/data/models/expense_request_model.dart';
import 'package:flutter_app/features/ledger/data/models/group_model.dart';
import 'package:flutter_app/features/ledger/data/repositories/ledger_repository_impl.dart';

/// Pushes queued expense and group writes (ANALYSIS.md §11, client-side
/// fallback: no server-side idempotency).
class LedgerSyncHandler implements SyncHandler {
  LedgerSyncHandler({required this._local, required this._remote});

  final LedgerLocalDataSource _local;
  final LedgerRemoteDataSource _remote;

  /// How much earlier than the first attempt a server record may claim to
  /// be created and still count as the same create (clock differences).
  static const Duration _clockTolerance = Duration(minutes: 10);
  static const int _badRequest = 400;
  static const int _forbidden = 403;

  @override
  Set<SyncOperation> get operations => const {
    SyncOperation.createExpense,
    SyncOperation.updateExpense,
    SyncOperation.deleteExpense,
    SyncOperation.settleShare,
    SyncOperation.setShareInBudget,
    SyncOperation.createGroup,
    SyncOperation.addGroupMember,
    SyncOperation.setSimplifyDebts,
    SyncOperation.leaveGroup,
    SyncOperation.deleteGroup,
  };

  @override
  Future<void> push(SyncQueueRow item) {
    final payload = _decode(item.payloadJson);
    return switch (SyncOperation.fromString(item.operation)) {
      SyncOperation.createExpense => _createExpense(item, payload),
      SyncOperation.updateExpense => _updateExpense(item, payload),
      SyncOperation.deleteExpense => _deleteExpense(item),
      SyncOperation.settleShare => _settleShare(item, payload),
      SyncOperation.setShareInBudget => _setShareInBudget(item, payload),
      SyncOperation.createGroup => _createGroup(item, payload),
      SyncOperation.addGroupMember => _addMember(item, payload),
      SyncOperation.setSimplifyDebts => _setSimplify(item, payload),
      SyncOperation.leaveGroup => _leaveGroup(item),
      SyncOperation.deleteGroup => _deleteGroup(item),
      _ => Future<void>.value(),
    };
  }

  @override
  Future<void> reject(SyncQueueRow item, String? message) async {
    final operation = SyncOperation.fromString(item.operation);
    switch (operation) {
      case SyncOperation.createExpense:
      case SyncOperation.updateExpense:
        await _failExpense(item.entityId, message);
      case SyncOperation.settleShare:
        final userId = _decode(item.payloadJson)[LedgerPayload.userId];
        if (userId is String) {
          await _local.setSplitPaid(
            expenseId: item.entityId,
            userId: userId,
            isPaid: false,
          );
        }
        await _failExpense(item.entityId, message);
      case SyncOperation.setShareInBudget:
        final payload = _decode(item.payloadJson);
        final userId = payload[LedgerPayload.userId];
        final value = payload[LedgerPayload.value];
        if (userId is String && value is bool) {
          await _local.setShareInBudget(
            expenseId: item.entityId,
            userId: userId,
            includeInBudget: !value,
          );
        }
        await _failExpense(item.entityId, message);
      case SyncOperation.deleteExpense:
        await _failExpense(item.entityId, message, isDeleted: false);
      case SyncOperation.addGroupMember:
        final userId = _decode(item.payloadJson)[LedgerPayload.userId];
        if (userId is String) {
          await _local.removeMember(item.entityId, userId);
        }
        await _failGroup(item.entityId, message);
      case SyncOperation.leaveGroup:
      case SyncOperation.deleteGroup:
        await _failGroup(item.entityId, message, isDeleted: false);
      case SyncOperation.createGroup:
      case SyncOperation.setSimplifyDebts:
        await _failGroup(item.entityId, message);
      case _:
        return;
    }
  }

  // Expenses.

  Future<void> _createExpense(
    SyncQueueRow item,
    Map<String, Object?> payload,
  ) async {
    final row = await _local.findExpense(item.entityId);
    if (row == null || row.serverId != null) {
      return;
    }
    final request = ExpenseRequestModel(payload);
    final serverGroupId = await _serverGroupId(request.groupId);
    final created =
        (item.outcomeUnknown
            ? await _findSentExpense(item, row, serverGroupId)
            : null) ??
        await _remote.createExpense({
          ...request.withGroup(serverGroupId),
          'id': _idForServer(row.id),
        });
    if (await _hasLaterWrites(item)) {
      await _local.linkExpense(row.id, created.id);
      await _local.adoptServerSplitIds(row.id, created);
    } else {
      await _local.storeServerExpense(created, localId: row.id);
    }
  }

  /// A create whose answer was lost may still have been saved: look for a
  /// record with the same content made since the first attempt that no
  /// local record claims yet.
  Future<ExpenseModel?> _findSentExpense(
    SyncQueueRow item,
    ExpenseRow row,
    String? serverGroupId,
  ) async {
    final server = await _remote.fetchExpenses();
    final linked = await _local.linkedExpenseServerIds();
    final since = item.createdAt.subtract(_clockTolerance);
    for (final candidate in server) {
      final same =
          !linked.contains(candidate.id) &&
          candidate.amountMinor == row.amountMinor &&
          candidate.payer.id == row.payerUserId &&
          candidate.description == row.description &&
          candidate.expenseDate.isAtSameMomentAs(row.expenseDate) &&
          candidate.groupId == serverGroupId &&
          candidate.isSettlement == row.isSettlement &&
          !candidate.createdAt.isBefore(since);
      if (same) {
        return candidate;
      }
    }
    return null;
  }

  Future<void> _updateExpense(
    SyncQueueRow item,
    Map<String, Object?> payload,
  ) async {
    final row = await _local.findExpense(item.entityId);
    if (row == null) {
      return;
    }
    final serverId = row.serverId;
    if (serverId == null) {
      throw const SyncDependencyException();
    }
    final base = item.baseUpdatedAt;
    if (base != null) {
      final server = await _remote.fetchExpenses();
      final current = server.where((expense) => expense.id == serverId);
      if (current.isEmpty) {
        throw const NotFoundException();
      }
      final serverUpdatedAt = current.first.updatedAt;
      if (serverUpdatedAt.isAfter(base)) {
        await _local.setExpenseState(
          row.id,
          SyncState.conflict,
          updatedAt: serverUpdatedAt,
        );
        return;
      }
    }
    final request = ExpenseRequestModel(payload);
    final serverGroupId = await _serverGroupId(request.groupId);
    final updated = await _remote.updateExpense(
      serverId,
      request.withGroup(serverGroupId),
    );
    if (!await _hasLaterWrites(item)) {
      await _local.storeServerExpense(updated, localId: row.id);
    }
  }

  Future<void> _deleteExpense(SyncQueueRow item) async {
    final row = await _local.findExpense(item.entityId);
    if (row == null) {
      return;
    }
    final serverId = row.serverId;
    if (serverId != null) {
      try {
        await _remote.deleteExpense(serverId);
      } on NotFoundException {
        // Already gone.
      }
    }
    await _local.deleteExpense(row.id);
  }

  Future<void> _settleShare(
    SyncQueueRow item,
    Map<String, Object?> payload,
  ) async {
    final row = await _local.findExpense(item.entityId);
    final userId = payload[LedgerPayload.userId];
    if (row == null || userId is! String) {
      return;
    }
    if (row.serverId == null) {
      throw const SyncDependencyException();
    }
    final splits = await _local.splitsOf(row.id);
    final share = splits.where((split) => split.userId == userId);
    if (share.isEmpty ||
        share.first.id.startsWith(LedgerRepositoryImpl.localPrefix)) {
      throw const SyncDependencyException();
    }
    await _remote.settleSplit(share.first.id);
    if (!await _hasLaterWrites(item)) {
      await _local.setExpenseState(row.id, SyncState.synced);
    }
  }

  Future<void> _setShareInBudget(
    SyncQueueRow item,
    Map<String, Object?> payload,
  ) async {
    final row = await _local.findExpense(item.entityId);
    final value = payload[LedgerPayload.value];
    if (row == null || value is! bool) {
      return;
    }
    final serverId = row.serverId;
    if (serverId == null) {
      throw const SyncDependencyException();
    }
    await _remote.setShareInBudget(serverId, include: value);
    if (!await _hasLaterWrites(item)) {
      await _local.setExpenseState(row.id, SyncState.synced);
    }
  }

  Future<void> _failExpense(
    String id,
    String? message, {
    bool? isDeleted,
  }) async {
    if (await _local.findExpense(id) != null) {
      await _local.setExpenseState(
        id,
        SyncState.failed,
        error: message,
        isDeleted: isDeleted,
      );
    }
  }

  // Groups.

  Future<void> _createGroup(
    SyncQueueRow item,
    Map<String, Object?> payload,
  ) async {
    final row = await _local.findGroup(item.entityId);
    if (row == null || row.serverId != null) {
      return;
    }
    final memberIds = [
      for (final id in payload[LedgerPayload.memberIds] as List? ?? const [])
        if (id is String) id,
    ];
    final description = payload[LedgerPayload.description];
    final created =
        (item.outcomeUnknown
            ? await _findSentGroup(item, row, memberIds)
            : null) ??
        await _remote.createGroup(
          id: _idForServer(row.id),
          name: row.name,
          description: description is String ? description : null,
          memberIds: memberIds,
        );
    if (await _hasLaterWrites(item)) {
      await _local.linkGroup(row.id, created.id);
    } else {
      await _local.storeServerGroup(created, localId: row.id);
    }
  }

  Future<GroupModel?> _findSentGroup(
    SyncQueueRow item,
    SplitGroupRow row,
    List<String> memberIds,
  ) async {
    final overview = await _remote.fetchOverview();
    final linked = await _local.linkedGroupServerIds();
    final since = item.createdAt.subtract(_clockTolerance);
    for (final candidate in overview.groups) {
      final admins = candidate.members
          .where((member) => member.role == GroupRole.admin.value)
          .map((member) => member.user.id)
          .toSet();
      final others = candidate.memberIds.difference(admins);
      final same =
          !linked.contains(candidate.id) &&
          candidate.name == row.name &&
          others.length == memberIds.length &&
          others.containsAll(memberIds) &&
          !candidate.createdAt.isBefore(since);
      if (same) {
        return candidate;
      }
    }
    return null;
  }

  Future<void> _addMember(
    SyncQueueRow item,
    Map<String, Object?> payload,
  ) async {
    final userId = payload[LedgerPayload.userId];
    if (userId is! String) {
      return;
    }
    final serverId = await _requireServerGroupId(item.entityId);
    if (serverId == null) {
      return;
    }
    try {
      await _remote.addGroupMember(groupId: serverId, userId: userId);
    } on ClientException catch (error) {
      // 400 here only means "already a member": a repeat.
      if (error.statusCode != _badRequest) {
        rethrow;
      }
    }
    await _local.confirmMember(item.entityId, userId);
  }

  /// The value is the target state; the endpoint only flips it, so read the
  /// current value first.
  Future<void> _setSimplify(
    SyncQueueRow item,
    Map<String, Object?> payload,
  ) async {
    final target = payload[LedgerPayload.value];
    final serverId = await _requireServerGroupId(item.entityId);
    if (target is! bool || serverId == null) {
      return;
    }
    final overview = await _remote.fetchOverview();
    final current = overview.groups.where((group) => group.id == serverId);
    if (current.isEmpty) {
      throw const NotFoundException();
    }
    if (current.first.simplifyDebts != target) {
      await _remote.toggleSimplify(serverId);
    }
    if (!await _hasLaterWrites(item)) {
      await _local.setGroupState(
        item.entityId,
        SyncState.synced,
        simplifyDebts: target,
      );
    }
  }

  Future<void> _leaveGroup(SyncQueueRow item) async {
    final row = await _local.findGroup(item.entityId);
    if (row == null) {
      return;
    }
    final serverId = row.serverId;
    if (serverId != null) {
      try {
        await _remote.leaveGroup(serverId);
      } on NotFoundException {
        // Already gone.
      }
    }
    await _local.deleteGroup(row.id);
  }

  Future<void> _deleteGroup(SyncQueueRow item) async {
    final row = await _local.findGroup(item.entityId);
    if (row == null) {
      return;
    }
    final serverId = row.serverId;
    if (serverId != null) {
      try {
        await _remote.deleteGroup(serverId);
      } on NotFoundException {
        // Already gone.
      } on UnauthorizedException catch (error) {
        // A repeat also gets 403 (the admin row is gone with the group).
        if (error.statusCode != _forbidden ||
            await _groupStillExists(serverId)) {
          rethrow;
        }
      }
    }
    await _local.deleteGroup(row.id);
  }

  Future<bool> _groupStillExists(String serverId) async {
    final overview = await _remote.fetchOverview();
    return overview.groups.any((group) => group.id == serverId);
  }

  Future<void> _failGroup(String id, String? message, {bool? isDeleted}) async {
    if (await _local.findGroup(id) != null) {
      await _local.setGroupState(
        id,
        SyncState.failed,
        error: message,
        isDeleted: isDeleted,
      );
    }
  }

  // Helpers.

  /// The ID sent with a create, so that sending it again saves it once. It is the
  /// same every time for one record. The `local-` marker stays out of it: it is
  /// how this app tells records the server does not know yet.
  static String _idForServer(String localId) =>
      localId.startsWith(LedgerRepositoryImpl.localPrefix)
      ? localId.substring(LedgerRepositoryImpl.localPrefix.length)
      : localId;

  /// Server ID of a local group, or null when the group row is gone.
  /// Throws when the group has not reached the server.
  Future<String?> _requireServerGroupId(String localId) async {
    final row = await _local.findGroup(localId);
    if (row == null) {
      return null;
    }
    final serverId = row.serverId;
    if (serverId == null) {
      throw const SyncDependencyException();
    }
    return serverId;
  }

  /// Server ID for a group referenced by an expense. A group that is no
  /// longer cached is sent as it is (it already has a server ID).
  Future<String?> _serverGroupId(String? localId) async {
    if (localId == null) {
      return null;
    }
    final row = await _local.findGroup(localId);
    if (row == null) {
      return localId.startsWith(LedgerRepositoryImpl.localPrefix)
          ? throw const SyncDependencyException()
          : localId;
    }
    final serverId = row.serverId;
    if (serverId == null) {
      throw const SyncDependencyException();
    }
    return serverId;
  }

  /// True when other writes for the same record wait behind [item]; the
  /// server copy must not overwrite them locally.
  Future<bool> _hasLaterWrites(SyncQueueRow item) async {
    final queued = await _local.queuedFor(item.entityId);
    return queued.any((other) => other.id != item.id);
  }

  static Map<String, Object?> _decode(String json) {
    final decoded = jsonDecode(json);
    return decoded is Map<String, Object?> ? decoded : const {};
  }
}
