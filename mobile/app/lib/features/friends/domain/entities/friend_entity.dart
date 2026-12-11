import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/domain/entities/person_ref.dart';

/// An accepted friend.
final class FriendEntity extends Equatable {
  const FriendEntity({required this.person, this.tag = ''});

  final PersonRef person;

  /// Legacy discriminator, normally empty.
  final String tag;

  String get id => person.id;

  @override
  List<Object?> get props => [person, tag];
}
