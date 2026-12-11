/// Where a locally stored record stands with the server.
enum SyncState {
  synced('synced'),
  pendingCreate('pendingCreate'),
  pendingUpdate('pendingUpdate'),
  pendingDelete('pendingDelete'),

  /// The server rejected the change (4xx). The user edits or discards it.
  failed('failed'),

  /// The record changed on the server after this edit was made.
  conflict('conflict');

  const SyncState(this.value);

  final String value;

  static SyncState fromString(String? value) {
    for (final state in values) {
      if (state.value == value) {
        return state;
      }
    }
    return synced;
  }

  bool get isPending =>
      this == pendingCreate || this == pendingUpdate || this == pendingDelete;

  bool get needsAttention => this == failed || this == conflict;
}
