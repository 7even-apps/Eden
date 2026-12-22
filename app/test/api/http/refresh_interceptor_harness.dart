import 'dart:convert';

import 'package:eden/api/http/api_http_client_io.dart';
import 'package:eden/core/auth/auth_session.dart';
import 'package:eden/core/auth/auth_token_storage.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import '../../helpers/in_memory_secure_store.dart';

const staleAccessToken = 'stale-access-token';
const staleRefreshToken = 'stale-refresh-token';
const freshAccessToken = 'fresh-access-token';
const freshRefreshToken = 'fresh-refresh-token';

const abrahamTestApiUrl = 'https://api.abraham.test';

const emetTestApiUrl = 'https://api.emet.test';

const refreshPath = '/v1/emet/auth/refresh';

void installAuthStorageFakes() {
  AuthTokenStorage.storeForTesting = InMemorySecureKeyValueStore();
}

void removeAuthStorageFakes() {
  AuthTokenStorage.resetStoreForTesting();
}

Future<AuthSession> registerStaleSession() async {
  await dotenv.load(fileName: 'assets/env/env.example');
  dotenv.env['ABRAHAM_API_URL'] = abrahamTestApiUrl;
  dotenv.env['EMET_API_URL'] = emetTestApiUrl;
  dotenv.env['APP_APPLICATION_CODE'] = 'eden-mobile';
  final session = AuthSession();
  await session.updateTokens(
    accessToken: staleAccessToken,
    refreshToken: staleRefreshToken,
    sessionId: 'session-1',
  );
  setApiHttpClientAuthSession(session);
  return session;
}

String refreshSuccessBody() => jsonEncode({
  'success': true,
  'data': {
    'accessToken': freshAccessToken,
    'refreshToken': freshRefreshToken,
    'sessionId': 'session-2',
  },
});

class RecordedRequest {
  RecordedRequest({
    required this.method,
    required this.url,
    required this.headers,
    required this.body,
  });

  final String method;
  final Uri url;

  final Map<String, String> headers;
  final List<int> body;

  String get bodyAsLatin1 => latin1.decode(body, allowInvalid: true);
}

class RecordingTransport extends http.BaseClient {
  RecordingTransport({
    this.acceptToken = freshAccessToken,
    this.delay = Duration.zero,
  });

  final String acceptToken;
  final Duration delay;
  final List<RecordedRequest> requests = [];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final authorization = request.headers['Authorization'];
    final bytes = await request.finalize().toBytes();
    requests.add(
      RecordedRequest(
        method: request.method,
        url: request.url,
        headers: {
          for (final entry in request.headers.entries)
            entry.key.toLowerCase(): entry.value,
        },
        body: bytes,
      ),
    );
    if (delay > Duration.zero) await Future<void>.delayed(delay);

    final authorized = authorization == 'Bearer $acceptToken';
    final payload = utf8.encode(
      authorized ? '{"success":true,"data":{"ok":true}}' : '{"ok":false}',
    );
    return http.StreamedResponse(
      Stream.value(payload),
      authorized ? 200 : 401,
      contentLength: payload.length,
      request: request,
    );
  }
}
