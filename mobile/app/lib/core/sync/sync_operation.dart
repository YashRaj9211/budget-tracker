/// Kinds of queued writes. Stored in `sync_queue.operation`.
enum SyncOperation {
  createExpense('createExpense'),
  updateExpense('updateExpense'),
  deleteExpense('deleteExpense'),
  settleShare('settleShare'),
  setShareInBudget('setShareInBudget'),
  createGroup('createGroup'),
  addGroupMember('addGroupMember'),
  setSimplifyDebts('setSimplifyDebts'),
  leaveGroup('leaveGroup'),
  deleteGroup('deleteGroup'),
  saveBudget('saveBudget'),
  deleteBudget('deleteBudget'),
  sendFriendRequest('sendFriendRequest'),
  acceptFriendRequest('acceptFriendRequest'),
  rejectFriendRequest('rejectFriendRequest');

  const SyncOperation(this.value);

  final String value;

  static SyncOperation? fromString(String value) {
    for (final operation in values) {
      if (operation.value == value) {
        return operation;
      }
    }
    return null;
  }

  /// Creates whose repeat would make a duplicate on the server.
  bool get isUnsafeToRepeat => this == createExpense || this == createGroup;
}
