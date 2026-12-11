import 'dart:async';

/// Runs one job at a time. Pushing the queue and replacing the cache with
/// server data share this lock, so a refresh never sees half a push.
class SyncLock {
  Future<void> _last = Future<void>.value();

  Future<T> run<T>(Future<T> Function() job) {
    final result = _last.then((_) => job());
    _last = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }
}
