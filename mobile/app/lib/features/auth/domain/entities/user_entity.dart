import 'package:equatable/equatable.dart';

/// The signed-in user, as returned by login, sign-up and token refresh.
final class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.email,
    required this.name,
    required this.username,
    this.tag,
    this.phone,
  });

  final String id;
  final String email;
  final String name;
  final String username;

  /// Legacy discriminator, normally empty. Shown as `@name#tag` when set.
  final String? tag;
  final String? phone;

  @override
  List<Object?> get props => [id, email, name, username, tag, phone];
}
