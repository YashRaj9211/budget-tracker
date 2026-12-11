import 'dart:async';

import 'package:equatable/equatable.dart';

import 'package:flutter_app/features/friends/domain/entities/friend_request_entity.dart';

enum FriendsTab { friends, pending }

sealed class FriendsEvent extends Equatable {
  const FriendsEvent();

  @override
  List<Object?> get props => const [];
}

final class WatchFriends extends FriendsEvent {
  const WatchFriends(this.userId);

  final String userId;

  @override
  List<Object?> get props => [userId];
}

final class SelectFriendsTab extends FriendsEvent {
  const SelectFriendsTab(this.tab);

  final FriendsTab tab;

  @override
  List<Object?> get props => [tab];
}

final class SendFriendRequest extends FriendsEvent {
  const SendFriendRequest(this.identifier);

  final String identifier;

  @override
  List<Object?> get props => [identifier];
}

final class AcceptFriendRequest extends FriendsEvent {
  const AcceptFriendRequest(this.request);

  final FriendRequestEntity request;

  @override
  List<Object?> get props => [request];
}

final class RejectFriendRequest extends FriendsEvent {
  const RejectFriendRequest(this.request);

  final FriendRequestEntity request;

  @override
  List<Object?> get props => [request];
}

final class RefreshFriendsList extends FriendsEvent {
  RefreshFriendsList({Completer<void>? completer})
    : completer = completer ?? Completer<void>();

  final Completer<void> completer;

  @override
  List<Object?> get props => [completer];
}
