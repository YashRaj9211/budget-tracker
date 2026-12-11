import 'package:equatable/equatable.dart';

final class DataSyncStatus extends Equatable {
  const DataSyncStatus({required this.isOnline, required this.pendingCount});

  final bool isOnline;

  /// Writes saved on the phone that the server does not have yet.
  final int pendingCount;

  @override
  List<Object?> get props => [isOnline, pendingCount];
}

/// Something worth telling the user that arrived over live updates.
enum LiveNotice { friendRequestReceived, friendRequestAccepted }
