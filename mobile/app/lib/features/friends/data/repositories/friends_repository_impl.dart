import 'dart:async';

import 'package:uuid/uuid.dart';

import 'package:flutter_app/core/domain/entities/sync_state.dart';
import 'package:flutter_app/core/error/failure_mapper.dart';
import 'package:flutter_app/core/error/failures.dart';
import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/core/sync/data_refresher.dart';
import 'package:flutter_app/core/sync/sync_lock.dart';
import 'package:flutter_app/core/sync/sync_operation.dart';
import 'package:flutter_app/core/sync/sync_service.dart';
import 'package:flutter_app/core/utils/app_logger.dart';
import 'package:flutter_app/features/friends/data/datasources/friends_local_data_source.dart';
import 'package:flutter_app/features/friends/data/datasources/friends_remote_data_source.dart';
import 'package:flutter_app/features/friends/domain/entities/friend_entity.dart';
import 'package:flutter_app/features/friends/domain/entities/friend_request_entity.dart';
import 'package:flutter_app/features/friends/domain/repositories/friends_repository.dart';

class FriendsRepositoryImpl implements FriendsRepository, DataRefresher {
  FriendsRepositoryImpl({
    required this._local,
    required this._remote,
    required this._syncService,
    required this._lock,
    this._uuid = const Uuid(),
  });

  final FriendsLocalDataSource _local;
  final FriendsRemoteDataSource _remote;
  final SyncService _syncService;
  final SyncLock _lock;
  final Uuid _uuid;

  static const String _localPrefix = 'local-';

  @override
  Stream<List<FriendEntity>> watchFriends() => _local.watchFriends();

  @override
  Stream<List<FriendRequestEntity>> watchRequests(String myUserId) =>
      _local.watchRequests(myUserId);

  @override
  Future<Result<void>> refresh() => _guard(refreshFromServer);

  @override
  Future<void> refreshFromServer() async {
    await _syncService.requestSync();
    await _lock.run(_reload);
  }

  Future<void> _reload() async {
    final (friends, friendships) = await (
      _remote.fetchFriends(),
      _remote.fetchFriendships(),
    ).wait;
    await _local.replaceFromServer(friends: friends, friendships: friendships);
  }

  @override
  Future<Result<void>> sendRequest({
    required String identifier,
    required String myUserId,
  }) {
    final text = identifier.trim();
    if (text.isEmpty) {
      return Future.value(
        const Failed(
          ValidationFailure(reason: ValidationReason.identifierRequired),
        ),
      );
    }
    return _write(() async {
      final id = '$_localPrefix${_uuid.v4()}';
      await _local.transaction(() async {
        await _local.putOutgoing(id: id, identifier: text, myUserId: myUserId);
        await _local.enqueue(
          SyncOperation.sendFriendRequest,
          id,
          payload: {FriendsPayload.identifier: text},
        );
      });
    });
  }

  @override
  Future<Result<void>> acceptRequest(FriendRequestEntity request) =>
      _write(() async {
        final row = await _local.findRequest(request.id);
        if (row == null) {
          return;
        }
        await _local.transaction(() async {
          await _local.acceptLocally(row);
          await _local.enqueue(
            SyncOperation.acceptFriendRequest,
            row.id,
            payload: {FriendsPayload.senderId: row.senderId},
          );
        });
      });

  @override
  Future<Result<void>> rejectRequest(FriendRequestEntity request) => _write(
    () async {
      final row = await _local.findRequest(request.id);
      if (row == null) {
        return;
      }
      await _local.transaction(() async {
        await _local.setState(row.id, SyncState.pendingDelete, isDeleted: true);
        await _local.enqueue(
          SyncOperation.rejectFriendRequest,
          row.id,
          payload: {FriendsPayload.senderId: row.senderId},
        );
      });
    },
  );

  @override
  Future<Result<void>> discardChange(String requestId) => _guard(() async {
    if (requestId.startsWith(_localPrefix)) {
      await _local.removeQueuedFor(requestId);
      await _local.deleteRequest(requestId);
      return;
    }
    await _lock.run(() async {
      await _local.removeQueuedFor(requestId);
      await _local.setState(requestId, SyncState.synced, isDeleted: false);
      await _reload();
    });
  });

  Future<Result<void>> _write(Future<void> Function() action) async {
    final result = await _guard(action);
    if (result is Success<void>) {
      unawaited(_syncService.requestSync());
    }
    return result;
  }

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } on Object catch (error, stackTrace) {
      AppLogger.error('Friends operation failed', error, stackTrace);
      return Failed(mapExceptionToFailure(error));
    }
  }
}

/// Keys of queued friend payloads.
abstract final class FriendsPayload {
  static const String identifier = 'identifier';
  static const String senderId = 'senderId';
}
