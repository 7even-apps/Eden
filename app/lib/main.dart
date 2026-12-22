import 'dart:async';

import 'package:eden/app.dart';
import 'package:eden/core/bootstrap/app_startup.dart';
import 'package:eden/core/config/app_config.dart';
import 'package:eden/core/observability/client_error_reporter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  ClientErrorReporter? reporter;

  await runZonedGuarded(
    () async {
      await ensureAppInitialized();
      reporter = ClientErrorReporter(
        baseUrl: AppConfig.abrahamApiUrl,
        app: 'eden-mobile',
        platform: defaultTargetPlatform.name,
      );
      installClientErrorReporting(reporter!);
      runApp(const EdenApp());
    },
    (error, stack) {
      final r = reporter;
      if (r == null) {
        debugPrint(
          'Falha no bootstrap, antes do reporter existir: $error\n$stack',
        );
        return;
      }
      r.report(error, stack);
    },
  );
}
