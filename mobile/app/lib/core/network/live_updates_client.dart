import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:web_socket_channel/io.dart';

import 'package:flutter_app/core/constants/api_endpoints.dart';
import 'package:flutter_app/core/constants/app_config.dart';
import 'package:flutter_app/core/network/session_storage.dart';
import 'package:flutter_app/core/utils/app_logger.dart';
import 'package:flutter_app/core/utils/json_reader.dart';

/// Events the server pushes over the WebSocket (no payload).
enum LiveEvent {
  refetchExpenses('REFETCH_EXPENSES'),
  friendRequestReceived('FRIEND_REQUEST_RECEIVED'),
  friendRequestAccepted('FRIEND_REQUEST_ACCEPTED'),
  friendRequestRejected('FRIEND_REQUEST_REJECTED');

  const LiveEvent(this.value);

  final String value;

  static LiveEvent? fromString(String? value) {
    for (final event in values) {
      if (event.value == value) {
        return event;
      }
    }
    return null;
  }
}

/// Keeps one WebSocket open while started and reconnects with backoff.
/// The token goes in the `Authorization` header, never in the URL.
class LiveUpdatesClient {
  LiveUpdatesClient(this._sessionStorage);

  final SessionStorage _sessionStorage;

  static const String _eventKey = 'event';
  static const String _authorization = 'Authorization';
  static const String _bearer = 'Bearer';
  static const String _secureScheme = 'wss';
  static const String _plainScheme = 'ws';
  static const String _https = 'https';
  static const Duration _pingInterval = Duration(seconds: 30);
  static const Duration _baseDelay = Duration(seconds: 2);
  static const int _maxExponent = 5;

  final StreamController<LiveEvent> _events =
      StreamController<LiveEvent>.broadcast();
  IOWebSocketChannel? _channel;
  StreamSubscription<Object?>? _subscription;
  Timer? _reconnectTimer;
  bool _active = false;
  int _failures = 0;

  Stream<LiveEvent> get events => _events.stream;

  void start() {
    if (_active) {
      return;
    }
    _active = true;
    unawaited(_connect());
  }

  Future<void> stop() async {
    _active = false;
    _reconnectTimer?.cancel();
    await _subscription?.cancel();
    _subscription = null;
    await _channel?.sink.close();
    _channel = null;
  }

  Future<void> _connect() async {
    final token = await _sessionStorage.readToken();
    if (!_active || token == null) {
      return;
    }
    final api = Uri.parse(AppConfig.apiUrl);
    final uri = api.replace(
      scheme: api.scheme == _https ? _secureScheme : _plainScheme,
      path: ApiEndpoints.webSocket,
    );
    try {
      final channel = IOWebSocketChannel.connect(
        uri,
        headers: {_authorization: '$_bearer $token'},
        pingInterval: _pingInterval,
      );
      _channel = channel;
      await channel.ready;
      _failures = 0;
      _subscription = channel.stream.listen(
        _onMessage,
        onError: (Object error) => _scheduleReconnect(),
        onDone: _scheduleReconnect,
        cancelOnError: true,
      );
    } on Object catch (error, stackTrace) {
      AppLogger.error('Live updates connection failed', error, stackTrace);
      _scheduleReconnect();
    }
  }

  void _onMessage(Object? message) {
    if (message is! String) {
      return;
    }
    try {
      final decoded = jsonDecode(message);
      if (decoded is Map<String, dynamic>) {
        final event = LiveEvent.fromString(
          JsonReader.optionalString(decoded[_eventKey]),
        );
        if (event != null) {
          _events.add(event);
        }
      }
    } on FormatException {
      return;
    }
  }

  void _scheduleReconnect() {
    _subscription = null;
    _channel = null;
    if (!_active) {
      return;
    }
    _failures++;
    final exponent = math.min(_failures - 1, _maxExponent);
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(
      _baseDelay * math.pow(2, exponent).toInt(),
      () => unawaited(_connect()),
    );
  }
}
