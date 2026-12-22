import 'dart:async';
import 'dart:convert';

import 'package:eden/api/http/api_http_client_io.dart';
import 'package:eden/core/observability/client_error_reporter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _apiUrl = 'https://api.abraham.test';
const _traceId = '4bf92f3577b34da6a3ce929d0e0e4736';

class _ScriptedTransport extends http.BaseClient {
  _ScriptedTransport(this.respond);

  final http.StreamedResponse Function(http.BaseRequest request) respond;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async =>
      respond(request);
}

Stream<List<int>> _singleUse(List<List<int>> chunks) async* {
  for (final chunk in chunks) {
    yield chunk;
  }
}

http.StreamedResponse _response(
  http.BaseRequest request,
  int status,
  String body, {
  String contentType = 'application/json; charset=utf-8',
  bool withLength = true,
  int chunkSize = 0,
}) {
  final bytes = utf8.encode(body);
  final Stream<List<int>> stream;
  if (chunkSize > 0) {
    stream = _singleUse([
      for (var i = 0; i < bytes.length; i += chunkSize)
        bytes.sublist(
          i,
          i + chunkSize > bytes.length ? bytes.length : i + chunkSize,
        ),
    ]);
  } else {
    stream = Stream.value(bytes);
  }
  return http.StreamedResponse(
    stream,
    status,
    contentLength: withLength ? bytes.length : null,
    request: request,
    headers: {'content-type': contentType},
  );
}

String _errorBody({String? traceId = _traceId}) => jsonEncode({
  'success': false,
  'statusCode': 500,
  'messages': ['Erro interno'],
  'traceId': ?traceId,
});

void main() {
  late List<Map<String, dynamic>> reports;
  late DateTime now;
  Completer<void>? gate;

  setUp(() {
    reports = [];
    gate = null;
    now = DateTime.utc(2026, 10, 20, 12);
    resetServerErrorReportingForTesting(clock: () => now);
    setApiHttpClientErrorReporter(
      ClientErrorReporter(
        baseUrl: _apiUrl,
        app: 'abraham-mobile',
        httpClient: MockClient((request) async {
          reports.add(jsonDecode(request.body) as Map<String, dynamic>);
          final pending = gate;
          if (pending != null) await pending.future;
          return http.Response('', 204);
        }),
      ),
    );
  });

  tearDown(resetServerErrorReportingForTesting);

  Future<http.Response> get(
    String path,
    http.StreamedResponse Function(http.BaseRequest request) respond,
  ) async {
    final client = createApiHttpClientWithInner(_ScriptedTransport(respond));
    final streamed = await client.send(
      http.Request('GET', Uri.parse('$_apiUrl$path')),
    );
    final response = await http.Response.fromStream(streamed);
    await pumpEventQueue();
    return response;
  }

  test('ServerError_ReportsTraceIdFromBody', () async {
    await get('/v1/abraham/users', (r) => _response(r, 500, _errorBody()));

    expect(reports, hasLength(1));
    expect(reports.single['traceId'], _traceId);
    expect(reports.single['message'], 'HTTP 500 /v1/abraham/users');
  });

  test('ServerError_CallerStillReadsBody', () async {
    final body = _errorBody();

    final response = await get(
      '/v1/abraham/users',
      (r) => _response(r, 503, body, withLength: false, chunkSize: 7),
    );

    expect(response.statusCode, 503);
    expect(response.body, body);
    expect(response.headers['content-type'], contains('application/json'));
    expect(reports.single['traceId'], _traceId);
  });

  test('ClientError4xx_DoesNotReport', () async {
    final response = await get(
      '/v1/abraham/users',
      (r) => _response(r, 400, _errorBody()),
    );

    expect(response.statusCode, 400);
    expect(response.body, _errorBody());
    expect(reports, isEmpty);
  });

  test('Success_DoesNotReport', () async {
    await get('/v1/abraham/users', (r) => _response(r, 200, '{"ok":true}'));

    expect(reports, isEmpty);
  });

  test('ReportEndpoint5xx_DoesNotRecurse', () async {
    await get(
      '/v1/telemetry/client-errors',
      (r) => _response(r, 500, _errorBody()),
    );

    expect(reports, isEmpty);
  });

  Future<http.Response> fail(int status, String path, {String? body}) =>
      get(path, (r) => _response(r, status, body ?? _errorBody()));

  List<String> messages() => [
    for (final report in reports) report['message'] as String,
  ];

  test('ServerError_SameStatusAndRoute_ReportsOncePer60s', () async {
    await fail(500, '/v1/abraham/users');
    expect(messages(), ['HTTP 500 /v1/abraham/users']);

    now = now.add(const Duration(seconds: 30));
    await fail(500, '/v1/abraham/users');
    await fail(500, '/v1/abraham/anchor-30s');
    expect(messages(), [
      'HTTP 500 /v1/abraham/users',
      'HTTP 500 /v1/abraham/anchor-30s',
    ]);

    now = now.add(const Duration(seconds: 29));
    await fail(500, '/v1/abraham/users');
    await fail(500, '/v1/abraham/anchor-59s');
    expect(messages(), [
      'HTTP 500 /v1/abraham/users',
      'HTTP 500 /v1/abraham/anchor-30s',
      'HTTP 500 /v1/abraham/anchor-59s',
    ]);

    now = now.add(const Duration(seconds: 1));
    await fail(500, '/v1/abraham/users');
    expect(messages(), [
      'HTTP 500 /v1/abraham/users',
      'HTTP 500 /v1/abraham/anchor-30s',
      'HTTP 500 /v1/abraham/anchor-59s',
      'HTTP 500 /v1/abraham/users',
    ]);
  });

  test('ServerError_OtherStatusSameRoute_ReportsWithinWindow', () async {
    await fail(500, '/v1/abraham/users');
    now = now.add(const Duration(seconds: 1));
    await fail(502, '/v1/abraham/users');

    expect(messages(), [
      'HTTP 500 /v1/abraham/users',
      'HTTP 502 /v1/abraham/users',
    ]);
  });

  test('ServerError_KeyIsApiPathWithoutQuery', () async {
    await fail(500, '/v1/abraham/users?page=1');
    await fail(500, '/v1/abraham/users?page=2');
    await fail(500, '/v1/abraham/users/42');

    expect(messages(), [
      'HTTP 500 /v1/abraham/users',
      'HTTP 500 /v1/abraham/users/42',
    ]);
  });

  test('ServerError_NonStringTraceId_ReportsWithoutTraceId', () async {
    await fail(
      500,
      '/v1/abraham/users',
      body: jsonEncode({'success': false, 'traceId': 123}),
    );

    expect(reports, hasLength(1));
    expect(reports.single.containsKey('traceId'), isFalse);
  });

  test('ServerError_NonJsonBody_ReportsWithoutTraceId', () async {
    const html = '<html>502 Bad Gateway $_traceId</html>';

    final response = await get(
      '/v1/abraham/users',
      (r) => _response(r, 502, html, contentType: 'text/html'),
    );

    expect(response.body, html);
    expect(reports, hasLength(1));
    expect(reports.single.containsKey('traceId'), isFalse);
  });

  test('ServerError_OversizedBody_NotParsed_CallerReadsAll', () async {
    final big = jsonEncode({'traceId': _traceId, 'pad': 'x' * 40000});

    final response = await get(
      '/v1/abraham/users',
      (r) => _response(r, 500, big, withLength: false, chunkSize: 1000),
    );

    expect(response.body, big);
    expect(reports, hasLength(1));
    expect(reports.single.containsKey('traceId'), isFalse);
  });

  test('ServerError_OpenEndedBody_ReturnsBeforeBodyEnds', () async {
    final source = StreamController<List<int>>();
    final head = utf8.encode('{"traceId":"$_traceId","pad":"');
    final pad = utf8.encode('x' * 20000);
    final tail = utf8.encode('"}');
    source
      ..add(head)
      ..add(pad);

    final client = createApiHttpClientWithInner(
      _ScriptedTransport(
        (r) => http.StreamedResponse(
          source.stream,
          500,
          request: r,
          headers: {'content-type': 'application/json'},
        ),
      ),
    );
    final streamed = await client
        .send(http.Request('GET', Uri.parse('$_apiUrl/v1/abraham/users')))
        .timeout(const Duration(seconds: 2));

    source.add(tail);
    unawaited(source.close());
    final response = await http.Response.fromStream(streamed);
    await pumpEventQueue();

    expect(response.bodyBytes, [...head, ...pad, ...tail]);
    expect(reports, hasLength(1));
    expect(reports.single.containsKey('traceId'), isFalse);
  });

  test('ServerError_WithoutRegisteredReporter_PassesThrough', () async {
    resetServerErrorReportingForTesting();

    final response = await get(
      '/v1/abraham/users',
      (r) => _response(r, 500, _errorBody()),
    );

    expect(response.statusCode, 500);
    expect(response.body, _errorBody());
    expect(reports, isEmpty);
  });

  Future<http.StreamedResponse> sendRaw(
    String path,
    http.StreamedResponse Function(http.BaseRequest request) respond,
  ) => createApiHttpClientWithInner(
    _ScriptedTransport(respond),
  ).send(http.Request('GET', Uri.parse('$_apiUrl$path')));

  test('ServerError_HangingReport_DoesNotDelayCaller_KeepsMetadata', () async {
    final pending = Completer<void>();
    gate = pending;
    final body = _errorBody();
    final bytes = utf8.encode(body);

    final streamed = await sendRaw(
      '/v1/abraham/users',
      (r) => http.StreamedResponse(
        Stream.value(bytes),
        500,
        contentLength: bytes.length,
        request: r,
        reasonPhrase: 'Internal Server Error',
        headers: {'content-type': 'application/json'},
      ),
    ).timeout(const Duration(seconds: 2));

    expect(streamed.contentLength, bytes.length);
    expect(streamed.reasonPhrase, 'Internal Server Error');
    expect(streamed.request?.url.path, '/v1/abraham/users');
    final response = await http.Response.fromStream(streamed);
    expect(response.body, body);
    await pumpEventQueue();
    expect(reports.single['traceId'], _traceId);
    pending.complete();
  });

  test('ServerError_ErrorInsidePeek_PropagatesToCaller', () async {
    Stream<List<int>> broken() async* {
      yield utf8.encode('{"traceId":"$_traceId",');
      throw const FormatException('socket reset');
    }

    final streamed = await sendRaw(
      '/v1/abraham/users',
      (r) => http.StreamedResponse(
        broken(),
        500,
        request: r,
        headers: {'content-type': 'application/json'},
      ),
    );

    await expectLater(
      http.Response.fromStream(streamed),
      throwsA(isA<FormatException>()),
    );
    await pumpEventQueue();
    expect(reports, hasLength(1));
    expect(reports.single.containsKey('traceId'), isFalse);
  });

  test('ServerError_ErrorAfterPeek_PropagatesToCaller', () async {
    Stream<List<int>> broken() async* {
      yield utf8.encode('x' * 20000);
      yield utf8.encode('y' * 10);
      throw const FormatException('socket reset');
    }

    final streamed = await sendRaw(
      '/v1/abraham/users',
      (r) => http.StreamedResponse(
        broken(),
        500,
        request: r,
        headers: {'content-type': 'application/json'},
      ),
    );

    await expectLater(
      http.Response.fromStream(streamed),
      throwsA(isA<FormatException>()),
    );
  });

  test('ServerError_ConcurrentDistinctKeys_BothReported', () async {
    final pending = Completer<void>();
    gate = pending;

    await fail(500, '/v1/abraham/users');
    await fail(500, '/v1/abraham/licenses');

    expect(messages(), [
      'HTTP 500 /v1/abraham/users',
      'HTTP 500 /v1/abraham/licenses',
    ]);
    pending.complete();
  });

  test('ServerError_ExpiredKeysArePruned', () async {
    await fail(500, '/v1/abraham/a');
    await fail(500, '/v1/abraham/b');
    await fail(500, '/v1/abraham/c');
    expect(serverErrorReportKeyCountForTesting(), 3);

    now = now.add(const Duration(seconds: 60));
    await fail(500, '/v1/abraham/d');

    expect(serverErrorReportKeyCountForTesting(), 1);
  });

  test('ServerError_BodyExactlyAtPeekLimit_IsParsed', () async {
    final base = jsonEncode({'traceId': _traceId, 'p': ''});
    final pad = 16 * 1024 - utf8.encode(base).length;
    final body = jsonEncode({'traceId': _traceId, 'p': 'x' * pad});
    expect(utf8.encode(body).length, 16 * 1024);

    final response = await fail(500, '/v1/abraham/users', body: body);

    expect(response.body, body);
    expect(reports.single['traceId'], _traceId);
  });

  test('ServerError_UppercaseJsonContentType_IsParsed', () async {
    await get(
      '/v1/abraham/users',
      (r) => _response(
        r,
        500,
        _errorBody(),
        contentType: 'Application/Problem+JSON',
      ),
    );

    expect(reports.single['traceId'], _traceId);
  });

  test('ServerError_EmptyTraceId_ReportsWithoutTraceId', () async {
    await fail(500, '/v1/abraham/users', body: _errorBody(traceId: ''));

    expect(reports, hasLength(1));
    expect(reports.single.containsKey('traceId'), isFalse);
  });

  test('ServerError_CancelledBody_CancelsSource', () async {
    var sourceCancelled = false;
    final source = StreamController<List<int>>(
      onCancel: () => sourceCancelled = true,
    );
    source.add(utf8.encode('x' * 20000));

    final streamed = await sendRaw(
      '/v1/abraham/users',
      (r) => http.StreamedResponse(
        source.stream,
        500,
        request: r,
        headers: {'content-type': 'application/json'},
      ),
    ).timeout(const Duration(seconds: 2));
    final first = Completer<void>();
    final subscription = streamed.stream.listen((_) {
      if (!first.isCompleted) first.complete();
    });
    await first.future;
    await subscription.cancel();

    expect(sourceCancelled, isTrue);
  });
}
