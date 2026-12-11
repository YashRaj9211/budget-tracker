import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/friends/domain/entities/friend_request_entity.dart';
import 'package:flutter_app/features/friends/domain/repositories/friends_repository.dart';

class RejectFriendRequestUseCase {
  const RejectFriendRequestUseCase(this._repository);

  final FriendsRepository _repository;

  Future<Result<void>> call(FriendRequestEntity request) =>
      _repository.rejectRequest(request);
}
