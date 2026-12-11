import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/friends/domain/entities/friend_entity.dart';
import 'package:flutter_app/features/friends/domain/entities/friend_request_entity.dart';

abstract interface class FriendsRepository {
  Stream<List<FriendEntity>> watchFriends();

  /// Pending requests both ways, as seen by [myUserId].
  Stream<List<FriendRequestEntity>> watchRequests(String myUserId);

  Future<Result<void>> refresh();

  /// [identifier] is an email or a username (a leading `@` is fine).
  Future<Result<void>> sendRequest({
    required String identifier,
    required String myUserId,
  });

  Future<Result<void>> acceptRequest(FriendRequestEntity request);

  Future<Result<void>> rejectRequest(FriendRequestEntity request);

  Future<Result<void>> discardChange(String requestId);
}
