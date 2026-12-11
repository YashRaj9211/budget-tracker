import 'package:flutter_app/core/database/app_database.dart';
import 'package:flutter_app/core/sync/sync_operation.dart';

/// Pushes one kind of queued write. Implemented in each feature's data
/// layer and registered with `SyncService`.
abstract interface class SyncHandler {
  Set<SyncOperation> get operations;

  /// Sends [item]. Returns when the server has it (or it turned out to be
  /// already done). Throws an `AppException` otherwise.
  Future<void> push(SyncQueueRow item);

  /// The server refused [item] for good (4xx). Marks the local record so
  /// the user can edit or discard it.
  Future<void> reject(SyncQueueRow item, String? message);
}

/// The write can no longer be sent (for example it refers to a record whose
/// own create was rejected).
final class SyncDependencyException implements Exception {
  const SyncDependencyException();
}
