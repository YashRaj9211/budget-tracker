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
    this.failure,
  });

  final TransactionDetailsStatus status;
  final ExpenseEntity? expense;
  final String? categoryName;
  final Failure? failure;

  TransactionDetailsState copyWith({
    TransactionDetailsStatus? status,
    ExpenseEntity? expense,
    String? categoryName,
    Failure? failure,
  }) => TransactionDetailsState(
    status: status ?? this.status,
    expense: expense ?? this.expense,
    categoryName: categoryName ?? this.categoryName,
    failure: failure,
  );

  @override
  List<Object?> get props => [status, expense, categoryName, failure];
}
