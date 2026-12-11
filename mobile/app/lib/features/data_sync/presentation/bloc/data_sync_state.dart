import 'package:equatable/equatable.dart';

import 'package:flutter_app/features/data_sync/domain/entities/data_sync_status.dart';

enum DataSyncStatusKind { idle, active }

final class DataSyncState extends Equatable {
  const DataSyncState({
    this.status = DataSyncStatusKind.idle,
    this.isOnline = true,
    this.pendingCount = 0,
    this.notice,
    this.noticeCount = 0,
  });

  final DataSyncStatusKind status;
  final bool isOnline;
  final int pendingCount;

  /// The latest live notice; [noticeCount] changes with each one so a
  /// listener shows every notice once.
  final LiveNotice? notice;
  final int noticeCount;

  bool get isOffline => status == DataSyncStatusKind.active && !isOnline;

  DataSyncState copyWith({
    DataSyncStatusKind? status,
    bool? isOnline,
    int? pendingCount,
    LiveNotice? notice,
    int? noticeCount,
  }) => DataSyncState(
    status: status ?? this.status,
    isOnline: isOnline ?? this.isOnline,
    pendingCount: pendingCount ?? this.pendingCount,
    notice: notice ?? this.notice,
    noticeCount: noticeCount ?? this.noticeCount,
  );

  @override
  List<Object?> get props => [
    status,
    isOnline,
    pendingCount,
    notice,
    noticeCount,
  ];
}
