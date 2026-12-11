import 'package:equatable/equatable.dart';

/// Another user as embedded in expenses, groups and friend records: no
/// email or phone.
final class PersonRef extends Equatable {
  const PersonRef({required this.id, required this.name, this.username = ''});

  final String id;
  final String name;
  final String username;

  /// Name, or the username when the name is empty.
  String get displayName => name.trim().isEmpty ? username : name;

  /// "Asha Rao" → "Asha".
  String get firstName {
    final parts = displayName.trim().split(RegExp(r'\s+'));
    return parts.isEmpty ? displayName : parts.first;
  }

  /// Up to two initials.
  String get initials {
    final words = displayName
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .take(2);
    final letters = words.map((word) => word.substring(0, 1)).join();
    return letters.toUpperCase();
  }

  @override
  List<Object?> get props => [id, name, username];
}
