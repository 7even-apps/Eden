import 'package:eden/api/auth/auth_api.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

String _header(http.BaseRequest r, String name) {
  final lower = name.toLowerCase();
  for (final e in r.headers.entries) {
    if (e.key.toLowerCase() == lower) return e.value;
  }
  return '';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await dotenv.load(fileName: 'assets/env/env.example');
    dotenv.env['ABRAHAM_API_URL'] = 'https://api.abraham.test';
    dotenv.env['EMET_API_URL'] = 'https://api.emet.test';
    dotenv.env['APP_APPLICATION_CODE'] = 'eden-mobile';
  });

  test('postExternalLogin envia X-Client-Platform e applicationCode', () async {
    http.BaseRequest? seen;
    final mock = MockClient((request) async {
      seen = request;
      return http.Response(
        '{"success":true,"statusCode":200,"data":{"accessToken":"a","refreshToken":"r","tokenType":"Bearer","userId":"019d5607-1b8a-7a5e-9909-fe7d90805f20","email":"u@test.com","sessionId":"019d5607-1b8a-7a5e-9909-fe7d90805f21"}}',
        200,
      );
    });
    final r = await postExternalLogin(
      provider: 'Google',
      idToken: 'jwt-here',
      clientPlatform: 'android',
      httpClient: mock,
    );
    expect(r.success, isTrue);
    expect(_header(seen!, 'X-Client-Platform'), 'android');
    final body = (seen! as http.Request).body;
    expect(body.contains('"applicationCode":"eden-mobile"'), isTrue);
    expect(body.contains('"provider":"Google"'), isTrue);
  });

  test('postExternalLogin inclui name quando preenchido', () async {
    http.BaseRequest? seen;
    final mock = MockClient((request) async {
      seen = request;
      return http.Response(
        '{"success":true,"statusCode":200,"data":{"accessToken":"a","refreshToken":"r","tokenType":"Bearer","userId":"u","email":"e","sessionId":"s"}}',
        200,
      );
    });
    await postExternalLogin(
      provider: 'Apple',
      idToken: 'tok',
      name: '  Ana Silva ',
      clientPlatform: 'ios',
      httpClient: mock,
    );
    final body = (seen! as http.Request).body;
    expect(body.contains('"name":"Ana Silva"'), isTrue);
  });

  test('postRevokeSession POST com Bearer e sessionId no corpo', () async {
    http.BaseRequest? seen;
    final mock = MockClient((request) async {
      seen = request;
      return http.Response('', 200);
    });
    await postRevokeSession(
      accessToken: 'eyJhb.header.sig',
      sessionId: '019d5607-1b8a-7a5e-9909-fe7d90805f20',
      httpClient: mock,
    );
    expect(seen?.method, 'POST');
    expect(
      seen?.url.toString(),
      'https://api.emet.test/v1/emet/auth/sessions/revoke',
    );
    expect(_header(seen!, 'Authorization'), contains('Bearer'));
    final body = (seen! as http.Request).body;
    expect(body.contains('019d5607-1b8a-7a5e-9909-fe7d90805f20'), isTrue);
  });

  test(
    'postExternalLogin com 401 e corpo vazio devolve success false',
    () async {
      final mock = MockClient((_) async => http.Response('', 401));
      final r = await postExternalLogin(
        provider: 'Google',
        idToken: 'tok',
        httpClient: mock,
      );
      expect(r.success, isFalse);
      expect(r.statusCode, 401);
      expect(r.failureSummary, isNotNull);
    },
  );
}
