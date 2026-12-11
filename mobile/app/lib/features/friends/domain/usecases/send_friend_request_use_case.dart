import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/friends/domain/repositories/friends_repository.dart';

class SendFriendRequestUseCase {
  const SendFriendRequestUseCase(this._repository);

  final FriendsRepository _repository;

  Future<Result<void>> call({
    required String identifier,
    required String myUserId,
  }) => _repository.sendRequest(identifier: identifier, myUserId: myUserId);
}
