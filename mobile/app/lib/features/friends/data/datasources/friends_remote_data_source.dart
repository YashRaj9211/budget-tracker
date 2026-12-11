import 'package:dio/dio.dart';

import 'package:flutter_app/core/constants/api_endpoints.dart';
import 'package:flutter_app/core/network/dio_exception_mapper.dart';
import 'package:flutter_app/core/utils/json_reader.dart';
import 'package:flutter_app/features/friends/data/models/friendship_model.dart';

abstract interface class FriendsRemoteDataSource {
  Future<List<FriendModel>> fetchFriends();

  Future<List<FriendshipModel>> fetchFriendships();

  Future<void> sendRequest(String identifier);

  /// [senderId] is the sender's user ID, not the request ID.
  Future<void> acceptRequest(String senderId);

  Future<void> rejectRequest(String senderId);
}

class FriendsRemoteDataSourceImpl implements FriendsRemoteDataSource {
  const FriendsRemoteDataSourceImpl(this._dio);

  static const String _identifier = 'identifier';

  final Dio _dio;

  @override
  Future<List<FriendModel>> fetchFriends() => runApiCall(() async {
    final response = await _dio.get<Object?>(ApiEndpoints.friends);
    return JsonReader.mapList(response.data).map(FriendModel.fromJson).toList();
  });

  @override
  Future<List<FriendshipModel>> fetchFriendships() => runApiCall(() async {
    final response = await _dio.get<Object?>(ApiEndpoints.friendships);
    return JsonReader.mapList(response.data)
        .map(FriendshipModel.fromJson)
        .toList();
  });

  @override
  Future<void> sendRequest(String identifier) => runApiCall(() async {
    await _dio.post<Object?>(
      ApiEndpoints.sendFriendRequest,
      data: {_identifier: identifier},
    );
  });

  @override
  Future<void> acceptRequest(String senderId) => runApiCall(() async {
    await _dio.post<Object?>(ApiEndpoints.acceptFriendRequest(senderId));
  });

  @override
  Future<void> rejectRequest(String senderId) => runApiCall(() async {
    await _dio.post<Object?>(ApiEndpoints.rejectFriendRequest(senderId));
  });
}
