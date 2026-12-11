import 'package:flutter_app/core/error/exceptions.dart';
import 'package:flutter_app/features/auth/domain/entities/username_availability.dart';

/// `{"available": bool, "reason"?: string}`.
class UsernameAvailabilityModel {
  const UsernameAvailabilityModel({required this.isAvailable, this.reason});

  factory UsernameAvailabilityModel.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const ParsingException();
    }
    final available = json[_available];
    if (available is! bool) {
      throw const ParsingException();
    }
    final reason = json[_reason];
    return UsernameAvailabilityModel(
      isAvailable: available,
      reason: reason is String && reason.trim().isNotEmpty
          ? reason.trim()
          : null,
    );
  }

  static const String _available = 'available';
  static const String _reason = 'reason';

  final bool isAvailable;
  final String? reason;

  UsernameAvailability toEntity() =>
      UsernameAvailability(isAvailable: isAvailable, reason: reason);
}
