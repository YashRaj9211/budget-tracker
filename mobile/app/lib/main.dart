import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/app.dart';
import 'package:flutter_app/core/network/dio_client.dart';
import 'package:flutter_app/core/utils/app_logger.dart';
import 'package:flutter_app/features/auth/domain/usecases/get_current_session_use_case.dart';
import 'package:flutter_app/injection_container.dart' as di;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    AppLogger.error('Flutter error', details.exception, details.stack);
  };
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    AppLogger.error('Uncaught error', error, stackTrace);
    return true;
  };

  ensureSecureApiUrl();
  await di.init();
  final initialSession = await di.sl<GetCurrentSessionUseCase>()();

  runApp(App(initialSession: initialSession));
}
