import 'dart:convert';

import 'package:eden/api/http/api_http_client_io.dart';
import 'package:eden/core/observability/client_error_reporter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late List<http.Request> posted;
  late ClientErrorReporter reporter;

  setUp(() {
    posted = [];
    reporter = ClientErrorReporter(
      baseUrl: 'https://api.abraham.test',
      app: 'abraham-mobile',
      httpClient: MockClient((request) async {
        posted.add(request);
        return http.Response('', 204);
      }),
    );
  });

  Map<String, dynamic> sentBody() =>
      jsonDecode(posted.single.body) as Map<String, dynamic>;

  test('Report_WithTraceId_SendsField', () async {
    await reporter.report(
      StateError('boom'),
      null,
      traceId: '0af7651916cd43dd8448eb211c80319c',
    );

    expect(
      posted.single.url.toString(),
      'https://api.abraham.test/v1/telemetry/client-errors',
    );
    expect(sentBody()['traceId'], '0af7651916cd43dd8448eb211c80319c');
    expect(sentBody()['message'], contains('boom'));
  });

  test('Report_WithoutTraceId_OmitsField', () async {
    await reporter.report(StateError('boom'), null);

    expect(sentBody().containsKey('traceId'), isFalse);
    expect(sentBody()['message'], contains('boom'));
  });

  test('InstallClientErrorReporting_RoutesServerErrorsToReporter', () async {
    resetServerErrorReportingForTesting();
    final previousFlutterOnError = FlutterError.onError;
    final previousPlatformOnError = PlatformDispatcher.instance.onError;
    addTearDown(() {
      FlutterError.onError = previousFlutterOnError;
      PlatformDispatcher.instance.onError = previousPlatformOnError;
      resetServerErrorReportingForTesting();
    });

    installClientErrorReporting(reporter);
    final installedFlutterOnError = FlutterError.onError;
    FlutterError.onError = previousFlutterOnError;
    PlatformDispatcher.instance.onError = previousPlatformOnError;

    final client = createApiHttpClientWithInner(
      MockClient((_) async => http.Response('{}', 500)),
    );
    await client.get(Uri.parse('https://api.abraham.test/v1/abraham/users'));
    await pumpEventQueue();

    expect(installedFlutterOnError, isNot(same(previousFlutterOnError)));
    final sent = jsonDecode(posted.single.body) as Map<String, dynamic>;
    expect(sent['message'], 'HTTP 500 /v1/abraham/users');
  });
}
