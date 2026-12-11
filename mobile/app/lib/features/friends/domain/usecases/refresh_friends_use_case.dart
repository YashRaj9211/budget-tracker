import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/friends/domain/repositories/friends_repository.dart';

class RefreshFriendsUseCase {
  const RefreshFriendsUseCase(this._repository);

  final FriendsRepository _repository;

  Future<Result<void>> call() => _repository.refresh();
}
