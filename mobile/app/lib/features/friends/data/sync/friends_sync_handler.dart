import 'dart:convert';

import 'package:flutter_app/core/database/app_database.dart';
import 'package:flutter_app/core/domain/entities/sync_state.dart';
import 'package:flutter_app/core/error/exceptions.dart';
import 'package:flutter_app/core/sync/sync_handler.dart';
import 'package:flutter_app/core/sync/sync_operation.dart';
import 'package:flutter_app/features/friends/data/datasources/friends_local_data_source.dart';
import 'package:flutter_app/features/friends/data/datasources/friends_remote_data_source.dart';
import 'package:flutter_app/features/friends/data/models/friendship_model.dart';
import 'package:flutter_app/features/friends/data/repositories/friends_repository_impl.dart';

class FriendsSyncHandler implements SyncHandler {
  FriendsSyncHandler({required this._local, required this._remote});

  final FriendsLocalDataSource _local;
  final FriendsRemoteDataSource _remote;

  static const int _conflict = 409;

  @override
  Set<SyncOperation> get operations => const {
    SyncOperation.sendFriendRequest,
    SyncOperation.acceptFriendRequest,
    SyncOperation.rejectFriendRequest,
  };

  @override
  Future<void> push(SyncQueueRow item) async {
    final payload = _decode(item.payloadJson);
    switch (SyncOperation.fromString(item.operation)) {
      case SyncOperation.sendFriendRequest:
        final identifier = payload[FriendsPayload.identifier];
        if (identifier is! String) {
          return;
        }
        try {
          await _remote.sendRequest(identifier);
        } on ClientException catch (error) {
          // 409: already requested or already friends, so a repeat.
          if (error.statusCode != _conflict) {
            rethrow;
          }
        }
        await _local.deleteRequest(item.entityId);
        await _reload();
      case SyncOperation.acceptFriendRequest:
        final senderId = payload[FriendsPayload.senderId];
        if (senderId is! String) {
          return;
        }
        try {
          await _remote.acceptRequest(senderId);
        } on NotFoundException {
          if (!await _isFriendWith(senderId)) {
            rethrow;
          }
        }
        await _local.setState(item.entityId, SyncState.synced);
      case SyncOperation.rejectFriendRequest:
        final senderId = payload[FriendsPayload.senderId];
        if (senderId is! String) {
          return;
        }
        try {
          await _remote.rejectRequest(senderId);
        } on NotFoundException {
          // Already gone.
        }
        await _local.deleteRequest(item.entityId);
      case _:
        return;
    }
  }

  @override
  Future<void> reject(SyncQueueRow item, String? message) async {
    if (await _local.findRequest(item.entityId) == null) {
      return;
    }
    await _local.setState(
      item.entityId,
      SyncState.failed,
      error: message,
      isDeleted: item.operation == SyncOperation.rejectFriendRequest.value
          ? false
          : null,
      status: item.operation == SyncOperation.acceptFriendRequest.value
          ? FriendshipModel.pending
          : null,
    );
  }

  Future<bool> _isFriendWith(String userId) async {
    final friends = await _remote.fetchFriends();
    return friends.any((friend) => friend.id == userId);
  }

  Future<void> _reload() async {
    final (friends, friendships) = await (
      _remote.fetchFriends(),
      _remote.fetchFriendships(),
    ).wait;
    await _local.replaceFromServer(friends: friends, friendships: friendships);
  }

  static Map<String, Object?> _decode(String json) {
    final decoded = jsonDecode(json);
    return decoded is Map<String, Object?> ? decoded : const {};
  }
}
