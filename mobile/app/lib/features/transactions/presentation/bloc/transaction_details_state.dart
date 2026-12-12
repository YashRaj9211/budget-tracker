import 'package:equatable/equatable.dart';

import 'package:flutter_app/core/domain/entities/expense_entity.dart';
import 'package:flutter_app/core/error/failures.dart';

enum TransactionDetailsStatus {
  loading,
  loaded,
  notFound,
  deleting,
  deleted,
  failure,
}

final class TransactionDetailsState extends Equatable {
  const TransactionDetailsState({
    this.status = TransactionDetailsStatus.loading,
    this.expense,
    this.categoryName,
    this.account,
    this.failure,
    this.settledCount = 0,
    this.settleFailureCount = 0,
  });

  final TransactionDetailsStatus status;
  final ExpenseEntity? expense;
  final String? categoryName;

  /// Payment method saved with the entry on this phone.
  final String? account;
  final Failure? failure;

  /// Bumped when a share is settled, or fails to settle.
  final int settledCount;
  final int settleFailureCount;

  TransactionDetailsState copyWith({
    TransactionDetailsStatus? status,
    ExpenseEntity? expense,
    String? categoryName,
    String? account,
    Failure? failure,
    int? settledCount,
    int? settleFailureCount,
  }) => TransactionDetailsState(
    status: status ?? this.status,
    expense: expense ?? this.expense,
    categoryName: categoryName ?? this.categoryName,
    account: account ?? this.account,
    failure: failure,
    settledCount: settledCount ?? this.settledCount,
    settleFailureCount: settleFailureCount ?? this.settleFailureCount,
  );

  @override
  List<Object?> get props => [
    status,
    expense,
    categoryName,
    account,
    failure,
    settledCount,
    settleFailureCount,
  ];
}
