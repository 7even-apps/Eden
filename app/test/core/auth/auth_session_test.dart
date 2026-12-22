import 'package:eden/api/auth/auth_models.dart';
import 'package:eden/core/auth/auth_session.dart';
import 'package:eden/core/auth/auth_token_storage.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _login = LoginResponseData(
  accessToken: 'eyJ.access.sig',
  refreshToken: 'refresh',
  sessionId: 'session',
  userId: 'user-1',
  email: 'ana@eden.test',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await dotenv.load(fileName: 'assets/env/env.example');
    dotenv.env['EMET_API_URL'] = 'https://api.emet.test';
  });

  test('começa sem sessão e hidrata vazia', () async {
    final session = AuthSession();
    expect(session.hydrated, isFalse);
    await session.hydrate();
    expect(session.hydrated, isTrue);
    expect(session.isLoggedIn, isFalse);
  });

  test('persistLogin grava, notifica e sobrevive à hidratação', () async {
    final session = AuthSession();
    var notified = 0;
    session.addListener(() => notified++);
    await session.persistLogin(_login);
    expect(notified, 1);
    expect(session.isLoggedIn, isTrue);
    expect(session.userEmail, 'ana@eden.test');

    final rehydrated = AuthSession();
    await rehydrated.hydrate();
    expect(rehydrated.isLoggedIn, isTrue);
    expect(rehydrated.userId, 'user-1');
    expect(rehydrated.sessionId, 'session');
  });

  test('updateTokens troca os tokens e preserva usuário', () async {
    final session = AuthSession();
    await session.persistLogin(_login);
    await session.updateTokens(
      accessToken: 'access-2',
      refreshToken: 'refresh-2',
      sessionId: 'session-2',
    );
    expect(session.accessToken, 'access-2');
    final stored = await AuthTokenStorage.read();
    expect(stored?.refreshToken, 'refresh-2');
    expect(stored?.userEmail, 'ana@eden.test');
  });

  test('o gate de política liga, persiste e desliga', () async {
    final session = AuthSession();
    await session.persistLogin(_login);
    await session.markPolicyReacceptanceRequired();
    expect(session.requiresPolicyReacceptance, isTrue);
    expect((await AuthTokenStorage.read())?.requiresPolicyReacceptance, isTrue);

    await session.updateTokens(
      accessToken: 'a',
      refreshToken: 'r',
      sessionId: 's',
    );
    expect(
      session.requiresPolicyReacceptance,
      isTrue,
      reason: 'refresh sem o gate não pode desligá-lo',
    );

    await session.clearPolicyReacceptanceRequired();
    expect(session.requiresPolicyReacceptance, isFalse);
  });

  test('signOut revoga a sessão no Emet e limpa tudo', () async {
    final session = AuthSession();
    await session.persistLogin(_login);
    http.Request? seen;
    final client = MockClient((request) async {
      seen = request;
      return http.Response('', 200);
    });
    await session.signOut(httpClient: client);
    expect(seen?.url.path, '/v1/emet/auth/sessions/revoke');
    expect(seen?.headers['Authorization'], 'Bearer eyJ.access.sig');
    expect(session.isLoggedIn, isFalse);
    expect(await AuthTokenStorage.read(), isNull);
  });

  test('signOut sem sessão não chama a rede', () async {
    final session = AuthSession();
    var calls = 0;
    await session.signOut(
      httpClient: MockClient((_) async {
        calls++;
        return http.Response('', 200);
      }),
    );
    expect(calls, 0);
  });
}
