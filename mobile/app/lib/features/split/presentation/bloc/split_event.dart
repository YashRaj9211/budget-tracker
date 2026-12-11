import 'dart:async';

import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/domain/entities/person_ref.dart';

sealed class SplitEvent extends Equatable {
  const SplitEvent();

  @override
  List<Object?> get props => const [];
}

final class WatchSplit extends SplitEvent {
  const WatchSplit(this.userId);

  final String userId;

  @override
  List<Object?> get props => [userId];
}

final class RefreshSplit extends SplitEvent {
  RefreshSplit({Completer<void>? completer})
    : completer = completer ?? Completer<void>();

  final Completer<void> completer;

  @override
  List<Object?> get props => [completer];
}

final class CreateGroup extends SplitEvent {
  const CreateGroup({
    required this.name,
    required this.description,
    required this.me,
    required this.members,
  });

  final String name;
  final String description;
  final PersonRef me;
  final List<PersonRef> members;

  @override
  List<Object?> get props => [name, description, me, members];
}
