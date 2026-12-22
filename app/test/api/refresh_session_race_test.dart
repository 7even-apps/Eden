import 'dart:async';

import 'package:eden/api/auth/auth_models.dart';
import 'package:eden/api/http/api_http_client_io.dart';
import 'package:eden/core/auth/auth_session.dart';
import 'package:eden/core/auth/auth_token_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'http/refresh_interceptor_harness.dart';

/// O refresh fica parado até o teste soltar a resposta, para a sessão mudar
/// no meio dele.
Future<http.StreamedResponse> _sendStaleRequest(
  Completer<http.Response> refreshReply,
) {
  debugRefreshClientFactory = () =>
      MockClient((request) => refreshReply.future);
  final request = http.Request(
    'GET',
    Uri.parse('$abrahamTestApiUrl/v1/abraham/users'),
  );
  request.headers['Authorization'] = 'Bearer $staleAccessToken';
  return createApiHttpClientWithInner(RecordingTransport()).send(request);
}

Future<void> _loginOtherAccount(AuthSession session) => session.persistLogin(
  const LoginResponseData(
    accessToken: 'other-access',
    refreshToken: 'other-refresh',
    sessionId: 'other-session',
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    installAuthStorageFakes();
    resetRefreshSingleFlightForTesting();
  });

  tearDown(() {
    debugRefreshClientFactory = null;
    resetRefreshSingleFlightForTesting();
    removeAuthStorageFakes();
  });

  group('refresh que volta depois de a sessão mudar', () {
    test('não ressuscita a sessão de quem saiu no meio do refresh', () async {
      final session = await registerStaleSession();
      final reply = Completer<http.Response>();
      final pending = _sendStaleRequest(reply);
      await Future<void>.delayed(Duration.zero);

      await session.signOutLocalOnly();
      reply.complete(http.Response(refreshSuccessBody(), 200));
      final response = await pending;

      expect(response.statusCode, 401);
      expect(session.isLoggedIn, isFalse);
      expect(await AuthTokenStorage.hasPersistedSession(), isFalse);
    });

    test('não sobrescreve os tokens de outra conta que entrou', () async {
      final session = await registerStaleSession();
      final reply = Completer<http.Response>();
      final pending = _sendStaleRequest(reply);
      await Future<void>.delayed(Duration.zero);

      await _loginOtherAccount(session);
      reply.complete(http.Response(refreshSuccessBody(), 200));
      await pending;

      expect(session.accessToken, 'other-access');
      expect(session.refreshToken, 'other-refresh');
      expect((await AuthTokenStorage.read())?.accessToken, 'other-access');
    });

    test('um 401 atrasado não desloga a conta que entrou depois', () async {
      final session = await registerStaleSession();
      final reply = Completer<http.Response>();
      final pending = _sendStaleRequest(reply);
      await Future<void>.delayed(Duration.zero);

      await _loginOtherAccount(session);
      reply.complete(http.Response('{"success":false}', 401));
      await pending;

      expect(session.isLoggedIn, isTrue);
      expect(session.accessToken, 'other-access');
    });
  });
}
