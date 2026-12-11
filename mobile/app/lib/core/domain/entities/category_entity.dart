import 'package:equatable/equatable.dart';

/// Server-owned shared category (`GET /categories`).
final class CategoryEntity extends Equatable {
  const CategoryEntity({
    required this.id,
    required this.name,
    required this.colorHex,
  });

  final String id;
  final String name;

  /// `#8ecae6`, may be empty.
  final String colorHex;

  @override
  List<Object?> get props => [id, name, colorHex];
}
