import 'package:equatable/equatable.dart';

sealed class DataSyncEvent extends Equatable {
  const DataSyncEvent();

  @override
  List<Object?> get props => const [];
}

/// The user signed in (or the app opened with a saved session).
final class StartDataSync extends DataSyncEvent {
  const StartDataSync(this.userId);

  final String userId;

  @override
  List<Object?> get props => [userId];
}

final class StopDataSync extends DataSyncEvent {
  const StopDataSync();
}
