import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:eden/api/auth/auth_api.dart';
import 'package:eden/api/http/trace_context.dart';
import 'package:eden/core/auth/auth_session.dart';
import 'package:eden/core/auth/jwt_expiry.dart';
import 'package:eden/core/observability/client_error_reporter.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

bool _isLocalDevHost(String host) {
  return host == 'localhost' ||
      host == '127.0.0.1' ||
      host == '::1' ||
      host == '10.0.2.2';
}

AuthSession? _globalAuthSession;

void setApiHttpClientAuthSession(AuthSession session) {
  _globalAuthSession = session;
}

const String _clientErrorsPath = '/v1/telemetry/client-errors';
const Duration _serverErrorReportWindow = Duration(seconds: 60);
const int _serverErrorBodyPeekLimit = 16 * 1024;

ClientErrorReporter? _globalErrorReporter;
DateTime Function() _serverErrorClock = DateTime.now;
final Map<String, DateTime> _lastServerErrorReport = {};

void setApiHttpClientErrorReporter(ClientErrorReporter reporter) {
  _globalErrorReporter = reporter;
}

@visibleForTesting
void resetServerErrorReportingForTesting({DateTime Function()? clock}) {
  _globalErrorReporter = null;
  _lastServerErrorReport.clear();
  _serverErrorClock = clock ?? DateTime.now;
}

@visibleForTesting
int serverErrorReportKeyCountForTesting() => _lastServerErrorReport.length;

class _ApiServerError implements Exception {
  _ApiServerError(this.statusCode, this.path);

  final int statusCode;
  final String path;

  @override
  String toString() => 'HTTP $statusCode $path';
}

bool _hasJsonBody(http.StreamedResponse response) =>
    (response.headers['content-type'] ?? '').toLowerCase().contains('json');

bool _isServerErrorReportDue(String key) {
  final now = _serverErrorClock();
  final last = _lastServerErrorReport[key];
  if (last != null && now.difference(last) < _serverErrorReportWindow) {
    return false;
  }
  _lastServerErrorReport.removeWhere(
    (_, reportedAt) => now.difference(reportedAt) >= _serverErrorReportWindow,
  );
  _lastServerErrorReport[key] = now;
  return true;
}

String? _traceIdFromJson(List<int> bytes) {
  try {
    final decoded = jsonDecode(utf8.decode(bytes));
    if (decoded is Map<String, dynamic>) {
      final traceId = decoded['traceId'];
      if (traceId is String && traceId.isNotEmpty) return traceId;
    }
    return null;
  } on FormatException {
    return null;
  }
}

class _PeekedBody {
  _PeekedBody({
    required this.prefix,
    required this.complete,
    required this.body,
  });

  final List<int> prefix;
  final bool complete;
  final Stream<List<int>> body;
}

Future<_PeekedBody> _peekBody(Stream<List<int>> source, int limit) async {
  final iterator = StreamIterator(source);
  final buffered = <List<int>>[];
  var length = 0;
  var exhausted = false;
  Object? failure;
  StackTrace? failureStack;
  try {
    while (length <= limit) {
      if (!await iterator.moveNext()) {
        exhausted = true;
        break;
      }
      buffered.add(iterator.current);
      length += iterator.current.length;
    }
  } on Object catch (error, stack) {
    failure = error;
    failureStack = stack;
  }

  Stream<List<int>> replay() async* {
    try {
      for (final chunk in buffered) {
        yield chunk;
      }
      if (failure != null) {
        Error.throwWithStackTrace(failure, failureStack!);
      }
      if (!exhausted) {
        while (await iterator.moveNext()) {
          yield iterator.current;
        }
      }
    } finally {
      await iterator.cancel();
    }
  }

  final complete = exhausted && failure == null && length <= limit;
  return _PeekedBody(
    prefix: complete ? [for (final chunk in buffered) ...chunk] : const [],
    complete: complete,
    body: replay(),
  );
}

http.StreamedResponse _withBody(
  http.StreamedResponse response,
  Stream<List<int>> body,
) => http.StreamedResponse(
  body,
  response.statusCode,
  contentLength: response.contentLength,
  request: response.request,
  headers: response.headers,
  isRedirect: response.isRedirect,
  persistentConnection: response.persistentConnection,
  reasonPhrase: response.reasonPhrase,
);

Future<http.StreamedResponse> _reportServerError(
  http.BaseRequest request,
  http.StreamedResponse response,
) async {
  if (response.statusCode < 500) return response;
  final reporter = _globalErrorReporter;
  if (reporter == null) return response;
  if (request.url.path.endsWith(_clientErrorsPath)) return response;

  final path = request.url.path;
  if (!_isServerErrorReportDue('${response.statusCode} $path')) {
    return response;
  }

  var forwarded = response;
  String? traceId;
  if (_hasJsonBody(response)) {
    final peeked = await _peekBody(response.stream, _serverErrorBodyPeekLimit);
    forwarded = _withBody(response, peeked.body);
    if (peeked.complete) traceId = _traceIdFromJson(peeked.prefix);
  }

  unawaited(
    reporter.reportServerError(
      _ApiServerError(response.statusCode, path),
      traceId: traceId,
    ),
  );
  return forwarded;
}

@visibleForTesting
http.Client Function()? debugRefreshClientFactory;

@visibleForTesting
http.Client createApiHttpClientWithInner(http.Client inner) =>
    _RefreshInterceptorClient(inner);

@visibleForTesting
void resetRefreshSingleFlightForTesting() {
  _RefreshInterceptorClient.debugResetSingleFlight();
}

Future<String?> ensureFreshAccessToken({
  Duration leeway = const Duration(seconds: 60),
  DateTime Function()? clock,
}) async {
  final session = _globalAuthSession;
  if (session == null) return null;
  final current = session.accessToken;
  if (current == null || current.isEmpty) return null;
  final now = clock?.call() ?? DateTime.now().toUtc();
  if (!jwtExpiresWithin(current, leeway, now)) return current;
  final refreshToken = session.refreshToken;
  if (refreshToken == null || refreshToken.isEmpty) return current;
  await _RefreshInterceptorClient._refreshSingleFlight(refreshToken, session);
  return session.accessToken;
}

http.Client createApiHttpClient() {
  http.Client inner;
  if (!kReleaseMode) {
    final ioClient = HttpClient();
    ioClient.badCertificateCallback = (cert, host, port) =>
        _isLocalDevHost(host);
    inner = IOClient(ioClient);
  } else {
    inner = http.Client();
  }
  return _RefreshInterceptorClient(_TraceparentInjector(inner));
}

class _TraceparentInjector extends http.BaseClient {
  _TraceparentInjector(this._inner);
  final http.Client _inner;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    if (!request.headers.containsKey('traceparent')) {
      request.headers['traceparent'] = TraceContext.newTraceparent();
    }
    return _inner.send(request);
  }

  @override
  void close() => _inner.close();
}

class _RefreshInterceptorClient extends http.BaseClient {
  _RefreshInterceptorClient(this._inner);

  final http.Client _inner;

  static Future<bool>? _refreshInFlight;

  static const Object _refreshZoneKey = #edenRefreshInFlight;

  static bool get _insideRefresh => Zone.current[_refreshZoneKey] == true;

  @visibleForTesting
  static void debugResetSingleFlight() {
    _refreshInFlight = null;
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final response = await _sendRefreshingOn401(request);
    return _reportServerError(request, response);
  }

  Future<http.StreamedResponse> _sendRefreshingOn401(
    http.BaseRequest request,
  ) async {
    final outboundRequest = await _prepareOutboundRequest(request);

    final response = await _inner.send(outboundRequest);

    if (response.statusCode != 401) return response;

    final authSession = _globalAuthSession;
    if (authSession == null) return response;

    final refreshToken = authSession.refreshToken;
    if (refreshToken == null || refreshToken.isEmpty) return response;

    if (_insideRefresh) return response;

    try {
      final refreshed = await _refreshSingleFlight(refreshToken, authSession);
      if (!refreshed) return response;

      final newAccessToken = authSession.accessToken;
      if (newAccessToken == null) return response;

      final retryRequest = _copyRequestWithNewToken(
        outboundRequest,
        newAccessToken,
      );
      return await _inner.send(retryRequest);
    } catch (_) {
      return response;
    }
  }

  static Future<bool> _refreshSingleFlight(
    String refreshToken,
    AuthSession authSession,
  ) {
    final inflight = _refreshInFlight;
    if (inflight != null) return inflight;

    final completer = Completer<bool>();
    final future = completer.future;
    _refreshInFlight = future;

    void settle({required bool refreshed}) {
      if (identical(_refreshInFlight, future)) _refreshInFlight = null;
      if (!completer.isCompleted) completer.complete(refreshed);
    }

    unawaited(
      runZoned<Future<void>>(
        () => _doRefresh(refreshToken, authSession).then<void>(
          (ok) => settle(refreshed: ok),
          onError: (Object _) => settle(refreshed: false),
        ),
        zoneValues: {_refreshZoneKey: true},
      ),
    );

    return future;
  }

  static Future<bool> _doRefresh(
    String refreshToken,
    AuthSession authSession,
  ) async {
    final refreshClient = debugRefreshClientFactory?.call() ?? http.Client();
    try {
      final result = await postRefreshToken(
        refreshToken: refreshToken,
        httpClient: refreshClient,
      );

      // A sessão pode ter mudado enquanto o refresh estava no ar (saída ou
      // outra conta entrando). A resposta só vale para o token que foi
      // enviado: sem isso ela ressuscitaria a sessão de quem saiu ou
      // sobrescreveria (ou deslogaria) a conta nova.
      if (authSession.refreshToken != refreshToken) return false;

      if (result.statusCode == 401 || result.statusCode == 403) {
        await authSession.signOutLocalOnly();
        return false;
      }

      final data = result.data;
      if (!result.success || data == null) return false;

      await authSession.updateTokens(
        accessToken: data.accessToken,
        refreshToken: data.refreshToken,
        sessionId: data.sessionId,
        requiresPolicyReacceptance: data.requiresPolicyReacceptance,
      );
      return true;
    } catch (_) {
      return false;
    } finally {
      refreshClient.close();
    }
  }

  Future<http.BaseRequest> _prepareOutboundRequest(
    http.BaseRequest request,
  ) async {
    if (request is http.MultipartRequest) {
      return _bufferMultipartRequest(request);
    }
    return request;
  }

  Future<http.Request> _bufferMultipartRequest(
    http.MultipartRequest original,
  ) async {
    final bytes = await original.finalize().toBytes();
    final copy = http.Request(original.method, original.url);
    copy.bodyBytes = bytes;
    copy.followRedirects = original.followRedirects;
    copy.maxRedirects = original.maxRedirects;
    copy.persistentConnection = original.persistentConnection;
    copy.headers.addAll(original.headers);
    return copy;
  }

  http.BaseRequest _copyRequestWithNewToken(
    http.BaseRequest original,
    String newToken,
  ) {
    if (original is http.Request) {
      final copy = http.Request(original.method, original.url);
      copy.bodyBytes = original.bodyBytes;
      copy.encoding = original.encoding;
      copy.followRedirects = original.followRedirects;
      copy.maxRedirects = original.maxRedirects;
      copy.persistentConnection = original.persistentConnection;
      copy.headers.addAll(original.headers);
      copy.headers['Authorization'] = 'Bearer $newToken';
      return copy;
    }

    throw http.ClientException(
      'Não é possível repetir um ${original.runtimeType} depois de renovar o '
      'token: o stream do corpo é de uso único. Envie como http.Request ou '
      'http.MultipartRequest.',
      original.url,
    );
  }

  @override
  void close() {
    _inner.close();
    super.close();
  }
}
