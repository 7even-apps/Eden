import 'dart:async';
import 'dart:convert';

import 'package:eden/api/http/api_http_client_io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'refresh_interceptor_harness.dart';

String _jwtExpiringAt(DateTime expUtc) {
  String part(Map<String, dynamic> m) =>
      base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');
  return '${part({'alg': 'none'})}.${part({'exp': expUtc.millisecondsSinceEpoch ~/ 1000})}.sig';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final now = DateTime.utc(2026, 12, 1, 12);

  setUp(() {
    installAuthStorageFakes();
    resetRefreshSingleFlightForTesting();
  });

  tearDown(() {
    debugRefreshClientFactory = null;
    resetRefreshSingleFlightForTesting();
    removeAuthStorageFakes();
  });

  test('token longe de expirar volta sem refresh', () async {
    final session = await registerStaleSession();
    final valid = _jwtExpiringAt(now.add(const Duration(minutes: 9)));
    await session.updateTokens(
      accessToken: valid,
      refreshToken: staleRefreshToken,
      sessionId: 'session-1',
    );
    var refreshCalls = 0;
    debugRefreshClientFactory = () => MockClient((request) async {
      refreshCalls++;
      return http.Response(refreshSuccessBody(), 200);
    });

    final token = await ensureFreshAccessToken(clock: () => now);

    expect(token, valid);
    expect(refreshCalls, 0);
  });

  test(
    'token perto de expirar renova no Emet com o refresh token no corpo',
    () async {
      final session = await registerStaleSession();
      await session.updateTokens(
        accessToken: _jwtExpiringAt(now.add(const Duration(seconds: 30))),
        refreshToken: staleRefreshToken,
        sessionId: 'session-1',
      );
      final seen = <http.Request>[];
      debugRefreshClientFactory = () => MockClient((request) async {
        seen.add(request);
        return http.Response(refreshSuccessBody(), 200);
      });

      final token = await ensureFreshAccessToken(clock: () => now);

      expect(token, freshAccessToken);
      expect(seen, hasLength(1));
      expect(seen.single.url.toString(), '$emetTestApiUrl$refreshPath');
      expect(jsonDecode(seen.single.body), {
        'refreshToken': staleRefreshToken,
        'applicationCode': 'eden-mobile',
      });
      expect(seen.single.headers.containsKey('X-Client-Platform'), isFalse);
    },
  );

  test('chamadas concorrentes com token vencido fazem um refresh só', () async {
    await registerStaleSession();
    var refreshCalls = 0;
    final gate = Completer<void>();
    debugRefreshClientFactory = () => MockClient((request) async {
      refreshCalls++;
      await gate.future;
      return http.Response(refreshSuccessBody(), 200);
    });

    final pending = [
      for (var i = 0; i < 4; i++) ensureFreshAccessToken(clock: () => now),
    ];
    gate.complete();
    final tokens = await Future.wait(pending);

    expect(refreshCalls, 1);
    expect(tokens, everyElement(freshAccessToken));
  });

  test('refresh recusado encerra a sessão e não devolve token', () async {
    final session = await registerStaleSession();
    debugRefreshClientFactory = () =>
        MockClient((request) async => http.Response('', 401));

    final token = await ensureFreshAccessToken(clock: () => now);

    expect(token, isNull);
    expect(session.isLoggedIn, isFalse);
  });
}
