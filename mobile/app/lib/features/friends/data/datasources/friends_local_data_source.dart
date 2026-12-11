import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:flutter_app/core/database/app_database.dart';
import 'package:flutter_app/core/database/daos/friends_dao.dart';
import 'package:flutter_app/core/domain/entities/person_ref.dart';
import 'package:flutter_app/core/domain/entities/sync_state.dart';
import 'package:flutter_app/core/sync/sync_operation.dart';
import 'package:flutter_app/features/friends/data/models/friendship_model.dart';
import 'package:flutter_app/features/friends/domain/entities/friend_entity.dart';
import 'package:flutter_app/features/friends/domain/entities/friend_request_entity.dart';

abstract interface class FriendsLocalDataSource {
  Stream<List<FriendEntity>> watchFriends();

  Stream<List<FriendRequestEntity>> watchRequests(String myUserId);

  Future<T> transaction<T>(Future<T> Function() action);

  Future<FriendshipRow?> findRequest(String id);

  Future<void> putOutgoing({
    required String id,
    required String identifier,
    required String myUserId,
  });

  /// Marks the request accepted and adds the sender as a friend.
  Future<void> acceptLocally(FriendshipRow request);

  Future<void> setState(
    String id,
    SyncState state, {
    String? error,
    bool? isDeleted,
    String? status,
  });

  Future<void> deleteRequest(String id);

  Future<void> replaceFromServer({
    required List<FriendModel> friends,
    required List<FriendshipModel> friendships,
  });

  Future<void> enqueue(
    SyncOperation operation,
    String requestId, {
    Map<String, Object?> payload = const {},
  });

  Future<void> removeQueuedFor(String requestId);
}

class FriendsLocalDataSourceImpl implements FriendsLocalDataSource {
  const FriendsLocalDataSourceImpl(this._db);

  final AppDatabase _db;

  FriendsDao get _dao => _db.friendsDao;

  @override
  Stream<List<FriendEntity>> watchFriends() => _dao.watchFriends().map(
    (rows) => List.unmodifiable(
      rows.map(
        (row) => FriendEntity(
          person: PersonRef(
            id: row.userId,
            name: row.name,
            username: row.username,
          ),
          tag: row.tag,
        ),
      ),
    ),
  );

  @override
  Stream<List<FriendRequestEntity>> watchRequests(String myUserId) =>
      _dao.watchFriendships().map(
        (rows) => List.unmodifiable([
          for (final row in rows)
            if (row.status == FriendshipModel.pending)
              _toRequest(row, myUserId),
        ]),
      );

  static FriendRequestEntity _toRequest(FriendshipRow row, String myUserId) {
    final isIncoming = row.receiverId == myUserId;
    return FriendRequestEntity(
      id: row.id,
      person: isIncoming
          ? PersonRef(
              id: row.senderId,
              name: row.senderName,
              username: row.senderUsername,
            )
          : PersonRef(
              id: row.receiverId,
              name: row.receiverName,
              username: row.receiverUsername,
            ),
      isIncoming: isIncoming,
      createdAt: row.createdAt,
      syncState: SyncState.fromString(row.syncStatus),
      syncError: row.syncError,
    );
  }

  @override
  Future<T> transaction<T>(Future<T> Function() action) =>
      _db.transaction(action);

  @override
  Future<FriendshipRow?> findRequest(String id) => _dao.findFriendship(id);

  @override
  Future<void> putOutgoing({
    required String id,
    required String identifier,
    required String myUserId,
  }) => _dao.putFriendship(
    FriendshipsCompanion.insert(
      id: id,
      receiverId: '',
      senderId: myUserId,
      status: FriendshipModel.pending,
      createdAt: DateTime.now().toUtc(),
      receiverName: Value(identifier),
      syncStatus: Value(SyncState.pendingCreate.value),
    ),
  );

  @override
  Future<void> acceptLocally(FriendshipRow request) =>
      _db.transaction(() async {
        await _dao.updateFriendship(
          request.id,
          FriendshipsCompanion(
            status: const Value(FriendshipModel.accepted),
            syncStatus: Value(SyncState.pendingUpdate.value),
          ),
        );
        await _dao.putFriend(
          FriendsCompanion.insert(
            userId: request.senderId,
            name: request.senderName,
            username: request.senderUsername,
          ),
        );
      });

  @override
  Future<void> setState(
    String id,
    SyncState state, {
    String? error,
    bool? isDeleted,
    String? status,
  }) => _dao.updateFriendship(
    id,
    FriendshipsCompanion(
      syncStatus: Value(state.value),
      syncError: Value(error),
      isDeleted: Value.absentIfNull(isDeleted),
      status: Value.absentIfNull(status),
    ),
  );

  @override
  Future<void> deleteRequest(String id) => _dao.deleteFriendship(id);

  @override
  Future<void> replaceFromServer({
    required List<FriendModel> friends,
    required List<FriendshipModel> friendships,
  }) => _dao.replaceFromServer(
    friendRows: [for (final friend in friends) friend.toCompanion()],
    friendshipRows: [
      for (final friendship in friendships) friendship.toCompanion(),
    ],
  );

  @override
  Future<void> enqueue(
    SyncOperation operation,
    String requestId, {
    Map<String, Object?> payload = const {},
  }) => _db.syncQueueDao.enqueue(
    SyncQueueCompanion.insert(
      operation: operation.value,
      entityId: requestId,
      payloadJson: Value(jsonEncode(payload)),
      createdAt: DateTime.now().toUtc(),
    ),
  );

  @override
  Future<void> removeQueuedFor(String requestId) =>
      _db.syncQueueDao.removeForEntity(requestId);
}
