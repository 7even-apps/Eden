import 'package:eden/core/auth/auth_token_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/in_memory_secure_store.dart';

const _tokens = LoginTokens(
  accessToken: 'access',
  refreshToken: 'refresh',
  sessionId: 'session',
  userId: 'user-1',
  userEmail: 'ana@eden.test',
  requiresPolicyReacceptance: true,
);

void main() {
  late InMemorySecureKeyValueStore secure;

  setUp(() {
    secure = InMemorySecureKeyValueStore();
    AuthTokenStorage.storeForTesting = secure;
  });

  tearDown(AuthTokenStorage.resetStoreForTesting);

  test('write e read devolvem a mesma sessão', () async {
    await AuthTokenStorage.write(_tokens);
    final t = await AuthTokenStorage.read();
    expect(t?.accessToken, 'access');
    expect(t?.refreshToken, 'refresh');
    expect(t?.sessionId, 'session');
    expect(t?.userId, 'user-1');
    expect(t?.userEmail, 'ana@eden.test');
    expect(t?.requiresPolicyReacceptance, isTrue);
  });

  test('as chaves usam o prefixo eden_', () async {
    await AuthTokenStorage.write(_tokens);
    expect(secure.values.keys, everyElement(startsWith('eden_')));
  });

  test('read devolve null sem access, refresh ou sessão', () async {
    expect(await AuthTokenStorage.read(), isNull);
    await AuthTokenStorage.write(_tokens);
    secure.values.remove(AuthTokenStorage.sessionIdKey);
    expect(await AuthTokenStorage.read(), isNull);
  });

  test('opcionais vazios são apagados, não gravados', () async {
    await AuthTokenStorage.write(_tokens);
    await AuthTokenStorage.write(
      const LoginTokens(
        accessToken: 'a2',
        refreshToken: 'r2',
        sessionId: 's2',
        userId: '  ',
      ),
    );
    expect(secure.values.containsKey(AuthTokenStorage.userIdKey), isFalse);
    expect(secure.values.containsKey(AuthTokenStorage.userEmailKey), isFalse);
    expect(
      secure.values.containsKey(AuthTokenStorage.requiresPolicyReacceptanceKey),
      isFalse,
    );
  });

  test('writeRequiresPolicyReacceptance liga e desliga a flag', () async {
    await AuthTokenStorage.writeRequiresPolicyReacceptance(value: true);
    expect(secure.values[AuthTokenStorage.requiresPolicyReacceptanceKey], '1');
    await AuthTokenStorage.writeRequiresPolicyReacceptance(value: false);
    expect(
      secure.values.containsKey(AuthTokenStorage.requiresPolicyReacceptanceKey),
      isFalse,
    );
  });

  test('hasPersistedSession e clear', () async {
    expect(await AuthTokenStorage.hasPersistedSession(), isFalse);
    await AuthTokenStorage.write(_tokens);
    expect(await AuthTokenStorage.hasPersistedSession(), isTrue);
    await AuthTokenStorage.clear();
    expect(secure.values, isEmpty);
    expect(await AuthTokenStorage.hasPersistedSession(), isFalse);
  });
}
