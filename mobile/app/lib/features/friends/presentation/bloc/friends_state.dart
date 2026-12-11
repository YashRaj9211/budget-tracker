import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/error/failures.dart';
import 'package:flutter_app/features/friends/domain/entities/friend_entity.dart';
import 'package:flutter_app/features/friends/domain/entities/friend_request_entity.dart';
import 'package:flutter_app/features/friends/presentation/bloc/friends_event.dart';

enum FriendsStatus { initial, loading, loaded, empty, failure }

/// What the last action did, so the page can show one message.
enum FriendsAction { none, requestSent, accepted, rejected }

final class FriendsState extends Equatable {
  const FriendsState({
    this.status = FriendsStatus.initial,
    this.tab = FriendsTab.friends,
    this.friends = const [],
    this.requests = const [],
    this.isSending = false,
    this.action = FriendsAction.none,
    this.actionName = '',
    this.actionCount = 0,
    this.failure,
  });

  final FriendsStatus status;
  final FriendsTab tab;
  final List<FriendEntity> friends;
  final List<FriendRequestEntity> requests;
  final bool isSending;
  final FriendsAction action;
  final String actionName;

  /// Increments with every action so equal messages still notify.
  final int actionCount;
  final Failure? failure;

  List<FriendRequestEntity> get received =>
      requests.where((request) => request.isIncoming).toList();
  List<FriendRequestEntity> get sent =>
      requests.where((request) => !request.isIncoming).toList();

  FriendsState copyWith({
    FriendsStatus? status,
    FriendsTab? tab,
    List<FriendEntity>? friends,
    List<FriendRequestEntity>? requests,
    bool? isSending,
    FriendsAction? action,
    String? actionName,
    Failure? failure,
    bool clearFailure = false,
  }) => FriendsState(
    status: status ?? this.status,
    tab: tab ?? this.tab,
    friends: List.unmodifiable(friends ?? this.friends),
    requests: List.unmodifiable(requests ?? this.requests),
    isSending: isSending ?? this.isSending,
    action: action ?? this.action,
    actionName: actionName ?? this.actionName,
    actionCount: action == null ? actionCount : actionCount + 1,
    failure: clearFailure ? null : failure ?? this.failure,
  );

  @override
  List<Object?> get props => [
    status,
    tab,
    friends,
    requests,
    isSending,
    action,
    actionName,
    actionCount,
    failure,
  ];
}
