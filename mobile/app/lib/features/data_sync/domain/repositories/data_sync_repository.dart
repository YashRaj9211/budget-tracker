import 'package:flutter_app/core/error/result.dart';
import 'package:flutter_app/features/data_sync/domain/entities/data_sync_status.dart';

/// Keeps the signed-in user's data in step with the server: pushes the
/// offline queue, listens for live updates and reloads data.
abstract interface class DataSyncRepository {
  /// Starts syncing for [userId]. Data left by another account is removed
  /// first.
  Future<void> start(String userId);

  /// Completes once [start] has made the local data [userId]'s own. Records
  /// saved earlier could still be removed with an earlier account's data.
  Future<void> waitUntilReady(String userId);

  Future<void> stop();

  /// Stops syncing and removes the user's data from the phone.
  Future<Result<void>> clearUserData();

  Future<Result<void>> refreshAll();

  Stream<DataSyncStatus> watchStatus();

  Stream<LiveNotice> watchNotices();
}
