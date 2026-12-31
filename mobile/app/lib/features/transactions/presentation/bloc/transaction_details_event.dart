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

/// Counts [userId]'s own share of a split in their budget, or leaves it out.
final class ChangeShareInBudget extends TransactionDetailsEvent {
  const ChangeShareInBudget({
    required this.userId,
    required this.includeInBudget,
  });

  final String userId;
  final bool includeInBudget;

  @override
  List<Object?> get props => [userId, includeInBudget];
}

/// Marks [userId]'s share of a split as paid.
final class SettleShare extends TransactionDetailsEvent {
  const SettleShare(this.userId);

  final String userId;

  @override
  List<Object?> get props => [userId];
}
