import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/domain/entities/person_ref.dart';
import 'package:flutter_app/core/domain/entities/sync_state.dart';

/// A pending friend request, seen from the signed-in user's side.
final class FriendRequestEntity extends Equatable {
  const FriendRequestEntity({
    required this.id,
    required this.person,
    required this.isIncoming,
    required this.createdAt,
    this.syncState = SyncState.synced,
    this.syncError,
  });

  final String id;

  /// The other person: the sender for incoming requests, the receiver for
  /// outgoing ones. For a request sent offline, only the typed name.
  final PersonRef person;
  final bool isIncoming;
  final DateTime createdAt;
  final SyncState syncState;
  final String? syncError;

  @override
  List<Object?> get props => [
    id,
    person,
    isIncoming,
    createdAt,
    syncState,
    syncError,
  ];
}
