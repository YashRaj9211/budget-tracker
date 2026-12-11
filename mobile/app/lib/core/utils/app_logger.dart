import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Debug-only logger. Never log tokens, request bodies or amounts.
abstract final class AppLogger {
  static const String _name = 'divvit';

  static void debug(String message) {
    if (kDebugMode) {
      developer.log(message, name: _name);
    }
  }

  static void error(String message, Object error, StackTrace? stackTrace) {
    if (kDebugMode) {
      developer.log(message, name: _name, error: error, stackTrace: stackTrace);
    }
  }
}
