import 'dart:async';
import 'dart:convert';

import 'package:eden/api/http/api_http_client.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ClientErrorReporter {
  ClientErrorReporter({
    required this.baseUrl,
    required this.app,
    this.version,
    this.platform,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 5),
  }) : _client = httpClient;

  final String baseUrl;

  final String app;

  final String? version;
  final String? platform;
  final Duration timeout;
  final http.Client? _client;

  String? currentRoute;

  bool _reporting = false;

  Future<void> report(
    Object error,
    StackTrace? stack, {
    String? traceId,
  }) async {
    if (_reporting) return;
    _reporting = true;
    try {
      await _post(error, stack, traceId);
    } finally {
      _reporting = false;
    }
  }

  Future<void> reportServerError(Object error, {String? traceId}) =>
      _post(error, null, traceId);

  Future<void> _post(Object error, StackTrace? stack, String? traceId) async {
    try {
      final client = _client ?? createApiHttpClient();
      final body = jsonEncode(<String, dynamic>{
        'app': app,
        if (version != null) 'version': version,
        if (platform != null) 'platform': platform,
        'message': error.toString(),
        if (stack != null) 'stack': stack.toString(),
        if (currentRoute != null) 'route': currentRoute,
        'traceId': ?traceId,
      });
      await client
          .post(
            Uri.parse('$baseUrl/v1/telemetry/client-errors'),
            headers: const {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(timeout);
    } catch (_) {}
  }

  void installGlobalHandlers() {
    final previousFlutterOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      previousFlutterOnError?.call(details);
      if (_shouldReport(details)) {
        unawaited(report(details.exception, details.stack));
      }
    };

    final previousPlatformOnError = PlatformDispatcher.instance.onError;
    PlatformDispatcher.instance.onError = (error, stack) {
      unawaited(report(error, stack));
      return previousPlatformOnError?.call(error, stack) ?? true;
    };
  }

  static bool _shouldReport(FlutterErrorDetails details) {
    final library = details.library ?? '';
    if (library.contains('image resource service')) return false;
    final text = details.exception.toString();
    if (text.contains('SocketException') ||
        text.contains('ClientException') ||
        text.contains('TimeoutException')) {
      return false;
    }
    return true;
  }
}

void installClientErrorReporting(ClientErrorReporter reporter) {
  reporter.installGlobalHandlers();
  setApiHttpClientErrorReporter(reporter);
}
