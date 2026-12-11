import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/error/failures.dart';
import 'package:flutter_app/features/split/domain/entities/split_overview.dart';

enum SplitStatus { initial, loading, loaded, empty, failure }

final class SplitState extends Equatable {
  const SplitState({
    this.status = SplitStatus.initial,
    this.overview,
    this.isCreating = false,
    this.createdCount = 0,
    this.failure,
  });

  final SplitStatus status;
  final SplitOverview? overview;
  final bool isCreating;

  /// Increments after each group is created, to close the sheet once.
  final int createdCount;
  final Failure? failure;

  SplitState copyWith({
    SplitStatus? status,
    SplitOverview? overview,
    bool? isCreating,
    int? createdCount,
    Failure? failure,
    bool clearFailure = false,
  }) => SplitState(
    status: status ?? this.status,
    overview: overview ?? this.overview,
    isCreating: isCreating ?? this.isCreating,
    createdCount: createdCount ?? this.createdCount,
    failure: clearFailure ? null : failure ?? this.failure,
  );

  @override
  List<Object?> get props => [
    status,
    overview,
    isCreating,
    createdCount,
    failure,
  ];
}
