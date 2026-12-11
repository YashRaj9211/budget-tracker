import 'package:drift/drift.dart';

import 'package:flutter_app/core/database/app_database.dart';
import 'package:flutter_app/core/domain/entities/sync_state.dart';
import 'package:flutter_app/core/utils/json_reader.dart';

/// `GET /friends` item. `user_id` repeats `id`.
class FriendModel {
  const FriendModel({
    required this.id,
    required this.name,
    required this.username,
    required this.tag,
  });

  factory FriendModel.fromJson(Map<String, dynamic> json) => FriendModel(
    id: JsonReader.id(json[_id]),
    name: JsonReader.string(json[_name]),
    username: JsonReader.string(json[_username]),
    tag: JsonReader.string(json[_tag]),
  );

  static const String _id = 'id';
  static const String _name = 'name';
  static const String _username = 'username';
  static const String _tag = 'tag';

  final String id;
  final String name;
  final String username;
  final String tag;

  FriendsCompanion toCompanion() => FriendsCompanion.insert(
    userId: id,
    name: name,
    username: username,
    tag: Value(tag),
  );
}

/// `GET /friendships` item: `userId`/`user` is the receiver,
/// `friendId`/`friend` the sender.
class FriendshipModel {
  const FriendshipModel({
    required this.id,
    required this.receiverId,
    required this.senderId,
    required this.status,
    required this.createdAt,
    required this.receiverName,
    required this.receiverUsername,
    required this.senderName,
    required this.senderUsername,
  });

  factory FriendshipModel.fromJson(Map<String, dynamic> json) {
    final receiver = JsonReader.optionalMap(json[_user]);
    final sender = JsonReader.optionalMap(json[_friend]);
    return FriendshipModel(
      id: JsonReader.id(json[_id]),
      receiverId: JsonReader.id(json[_userId]),
      senderId: JsonReader.id(json[_friendId]),
      status: JsonReader.string(json[_status]),
      createdAt: JsonReader.dateTime(json[_createdAt]),
      receiverName: JsonReader.string(receiver?[_name]),
      receiverUsername: JsonReader.string(receiver?[_username]),
      senderName: JsonReader.string(sender?[_name]),
      senderUsername: JsonReader.string(sender?[_username]),
    );
  }

  static const String pending = 'PENDING';
  static const String accepted = 'ACCEPTED';
  static const String _id = 'id';
  static const String _userId = 'userId';
  static const String _friendId = 'friendId';
  static const String _status = 'status';
  static const String _createdAt = 'createdAt';
  static const String _user = 'user';
  static const String _friend = 'friend';
  static const String _name = 'name';
  static const String _username = 'username';

  final String id;
  final String receiverId;
  final String senderId;
  final String status;
  final DateTime createdAt;
  final String receiverName;
  final String receiverUsername;
  final String senderName;
  final String senderUsername;

  FriendshipsCompanion toCompanion() => FriendshipsCompanion.insert(
    id: id,
    receiverId: receiverId,
    senderId: senderId,
    status: status,
    createdAt: createdAt,
    receiverName: Value(receiverName),
    receiverUsername: Value(receiverUsername),
    senderName: Value(senderName),
    senderUsername: Value(senderUsername),
    syncStatus: Value(SyncState.synced.value),
  );
}
