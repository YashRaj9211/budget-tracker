import 'package:equatable/equatable.dart';

sealed class TransactionDetailsEvent extends Equatable {
  const TransactionDetailsEvent();

  @override
  List<Object?> get props => const [];
}

final class WatchTransaction extends TransactionDetailsEvent {
  const WatchTransaction(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}

final class DeleteTransaction extends TransactionDetailsEvent {
  const DeleteTransaction();
}

/// Marks [userId]'s share of a split as paid.
final class SettleShare extends TransactionDetailsEvent {
  const SettleShare(this.userId);

  final String userId;

  @override
  List<Object?> get props => [userId];
}
