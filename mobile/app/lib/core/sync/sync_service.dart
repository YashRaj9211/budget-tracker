import 'dart:async';
import 'dart:math' as math;

import 'package:drift/drift.dart';

import 'package:flutter_app/core/database/app_database.dart';
import 'package:flutter_app/core/database/daos/sync_queue_dao.dart';
import 'package:flutter_app/core/error/exceptions.dart';
import 'package:flutter_app/core/network/network_info.dart';
import 'package:flutter_app/core/sync/sync_handler.dart';
import 'package:flutter_app/core/sync/sync_lock.dart';
import 'package:flutter_app/core/sync/sync_operation.dart';
import 'package:flutter_app/core/utils/app_logger.dart';

/// Pushes the `sync_queue` to the server one write at a time, oldest first.
///
/// - Network, timeout and 5xx: stop and try again later with backoff. A
///   create that may have reached the server is flagged `outcomeUnknown`
///   so its handler checks for a duplicate before sending it again.
/// - Other 4xx: the handler marks the record failed and the queue moves on.
/// - 401: stop; the auth interceptor ends the session.
class SyncService {
  SyncService({
    required this._queueDao,
    required this._networkInfo,
    required this._lock,
    required List<SyncHandler> handlers,
  }) : _handlers = {
         for (final handler in handlers)
           for (final operation in handler.operations) operation: handler,
       };

  final SyncQueueDao _queueDao;
  final NetworkInfo _networkInfo;
  final SyncLock _lock;
  final Map<SyncOperation, SyncHandler> _handlers;

  static const Duration _baseDelay = Duration(seconds: 5);
  static const Duration _maxDelay = Duration(minutes: 5);
  static const int _maxExponent = 6;
  static const int _forbidden = 403;

  StreamSubscription<bool>? _onlineSubscription;
  Timer? _retryTimer;
  Future<void>? _running;
  bool _again = false;

  /// Number of writes waiting to reach the server.
  Stream<int> watchPendingCount() => _queueDao.watchCount();

  /// Starts pushing whenever the phone comes online.
  void start() {
    _onlineSubscription ??= _networkInfo.onlineChanges.listen((online) {
      if (online) {
        unawaited(requestSync());
      }
    });
    unawaited(requestSync());
  }

  Future<void> stop() async {
    await _onlineSubscription?.cancel();
    _onlineSubscription = null;
    _retryTimer?.cancel();
    _retryTimer = null;
  }

  /// Pushes the queue now. Calls made while a push runs start one more
  /// pass when it ends.
  Future<void> requestSync() {
    final running = _running;
    if (running != null) {
      _again = true;
      return running;
    }
    final run = _drainLoop();
    _running = run;
    return run.whenComplete(() => _running = null);
  }

  Future<void> _drainLoop() async {
    do {
      _again = false;
      await _lock.run(_drain);
    } while (_again);
  }

  Future<void> _drain() async {
    if (!await _networkInfo.isOnline) {
      return;
    }
    while (true) {
      final item = await _queueDao.next();
      if (item == null) {
        return;
      }
      final waitUntil = item.nextAttemptAt;
      final now = DateTime.now().toUtc();
      if (waitUntil != null && waitUntil.isAfter(now)) {
        _scheduleRetry(waitUntil.difference(now));
        return;
      }
      final keepGoing = await _pushOne(item);
      if (!keepGoing) {
        return;
      }
    }
  }

  /// Returns false when the queue has to wait.
  Future<bool> _pushOne(SyncQueueRow item) async {
    final operation = SyncOperation.fromString(item.operation);
    final handler = operation == null ? null : _handlers[operation];
    if (operation == null || handler == null) {
      AppLogger.debug('Dropping unknown sync item ${item.operation}');
      await _queueDao.remove(item.id);
      return true;
    }
    try {
      await handler.push(item);
      await _queueDao.remove(item.id);
      return true;
    } on SyncDependencyException {
      await handler.reject(item, null);
      await _queueDao.remove(item.id);
      return true;
    } on UnauthorizedException catch (error) {
      if (error.statusCode == _forbidden) {
        await handler.reject(item, error.serverMessage);
        await _queueDao.remove(item.id);
        return true;
      }
      return false;
    } on ClientException catch (error) {
      await handler.reject(item, error.serverMessage);
      await _queueDao.remove(item.id);
      return true;
    } on NotFoundException catch (error) {
      await handler.reject(item, error.serverMessage);
      await _queueDao.remove(item.id);
      return true;
    } on NetworkException {
      await _backOff(item, outcomeUnknown: false);
      return false;
    } on AppException {
      // Timeout, 5xx, unreadable response: the server may have acted.
      await _backOff(item, outcomeUnknown: operation.isUnsafeToRepeat);
      return false;
    }
  }

  Future<void> _backOff(SyncQueueRow item, {required bool outcomeUnknown}) {
    final attempts = item.attemptCount + 1;
    final exponent = math.min(attempts - 1, _maxExponent);
    final delay = _baseDelay * math.pow(2, exponent).toInt();
    final capped = delay > _maxDelay ? _maxDelay : delay;
    _scheduleRetry(capped);
    return _queueDao.updateItem(
      item.id,
      SyncQueueCompanion(
        attemptCount: Value(attempts),
        outcomeUnknown: Value(item.outcomeUnknown || outcomeUnknown),
        nextAttemptAt: Value(DateTime.now().toUtc().add(capped)),
      ),
    );
  }

  void _scheduleRetry(Duration delay) {
    _retryTimer?.cancel();
    _retryTimer = Timer(delay, () => unawaited(requestSync()));
  }
}
