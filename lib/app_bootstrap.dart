import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:kinetix_courier/core/config/app_check_mode.dart';
import 'package:kinetix_courier/core/config/app_config.dart';
import 'package:kinetix_courier/core/config/app_config_check.dart';
import 'package:kinetix_courier/core/logging/app_logger.dart';
import 'package:kinetix_courier/di/injection.dart';
import 'package:kinetix_courier/services/attestation/app_check_activation.dart';
import 'package:kinetix_courier/services/notification/push_background_handler.dart';
import 'package:kinetix_courier/ui/app.dart';
import 'package:kinetix_courier/ui/config_error_app.dart';

abstract final class AppBootstrap {
  static Future<void> run() async {
    await runZonedGuarded<Future<void>>(
      () async {
        WidgetsFlutterBinding.ensureInitialized();
        _installErrorHandlers();

        final List<String> problems = AppConfigCheck.problems(
          httpBase: AppConfig.httpBase,
          wsBase: AppConfig.wsBase,
          mqttBase: AppConfig.mqttBase,
          firebase: AppConfig.firebaseDefines,
          appCheckProvider: AppConfig.appCheckProvider,
          releaseBuild: kReleaseMode,
        );
        final AppCheckMode? mode = AppCheckMode.fromDefine(
          AppConfig.appCheckProvider,
        );

        if (problems.isNotEmpty || mode == null) {
          _refuseToStart(problems);

          return;
        }

        final String? attestation = await AppCheckActivation.start(mode);

        if (attestation != null) {
          _refuseToStart(<String>[attestation]);

          return;
        }

        FirebaseMessaging.onBackgroundMessage(PushBackgroundHandler.handle);

        await AppInjection.configureDependencies();
        runApp(const KinetixCourierApp());
      },
      (Object error, StackTrace stackTrace) {
        AppLogger.error(
          'uncaught zone error',
          error: error,
          stackTrace: stackTrace,
        );
      },
    );
  }

  static void _installErrorHandlers() {
    FlutterError.onError = (FlutterErrorDetails details) {
      AppLogger.error(
        'uncaught Flutter framework error',
        error: details.exception,
        stackTrace: details.stack,
      );
      if (kDebugMode) {
        FlutterError.presentError(details);
      }
    };

    PlatformDispatcher.instance.onError =
        (Object error, StackTrace stackTrace) {
          AppLogger.error(
            'uncaught platform dispatcher error',
            error: error,
            stackTrace: stackTrace,
          );

          return true;
        };
  }

  static void _refuseToStart(List<String> problems) {
    AppLogger.error('refusing to start: ${problems.join(' ')}');
    runApp(new ConfigErrorApp(problems: problems));
  }
}
