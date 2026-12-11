import 'package:flutter_app/features/friends/domain/entities/friend_request_entity.dart';
import 'package:flutter_app/features/friends/domain/repositories/friends_repository.dart';

class WatchFriendRequestsUseCase {
  const WatchFriendRequestsUseCase(this._repository);

  final FriendsRepository _repository;

  Stream<List<FriendRequestEntity>> call(String myUserId) =>
      _repository.watchRequests(myUserId);
}
