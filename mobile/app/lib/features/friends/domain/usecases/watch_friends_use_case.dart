import 'package:flutter_app/features/friends/domain/entities/friend_entity.dart';
import 'package:flutter_app/features/friends/domain/repositories/friends_repository.dart';

class WatchFriendsUseCase {
  const WatchFriendsUseCase(this._repository);

  final FriendsRepository _repository;

  Stream<List<FriendEntity>> call() => _repository.watchFriends();
}
