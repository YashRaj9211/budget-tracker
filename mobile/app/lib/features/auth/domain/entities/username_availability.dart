import 'package:equatable/equatable.dart';

final class UsernameAvailability extends Equatable {
  const UsernameAvailability({required this.isAvailable, this.reason});

  final bool isAvailable;

  /// The server's explanation when the name is not available.
  final String? reason;

  @override
  List<Object?> get props => [isAvailable, reason];
}
