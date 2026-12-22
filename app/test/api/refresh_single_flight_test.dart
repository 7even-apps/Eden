import 'package:eden/api/http/api_http_client_io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'http/refresh_interceptor_harness.dart';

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

  group('refresh single-flight (ABR-01)', () {
    test('401 renova o token e repete a requisição original', () async {
      await registerStaleSession();

      var refreshCalls = 0;
      final refreshedPaths = <String>[];
      debugRefreshClientFactory = () => MockClient((request) async {
        refreshCalls++;
        refreshedPaths.add(request.url.path);
        return http.Response(refreshSuccessBody(), 200);
      });

      final transport = RecordingTransport();
      final request = http.Request(
        'GET',
        Uri.parse('$abrahamTestApiUrl/v1/abraham/users'),
      );
      request.headers['Authorization'] = 'Bearer $staleAccessToken';

      final response = await createApiHttpClientWithInner(
        transport,
      ).send(request);

      expect(response.statusCode, 200);
      expect(refreshCalls, 1);
      expect(refreshedPaths.single, refreshPath);
      expect(transport.requests, hasLength(2));
      expect(
        transport.requests.first.headers['authorization'],
        'Bearer $staleAccessToken',
      );
      expect(
        transport.requests.last.headers['authorization'],
        'Bearer $freshAccessToken',
        reason: 'a repetição tem de levar o token NOVO',
      );
    });

    test(
      'N 401s realmente concorrentes disparam UMA única chamada de refresh',
      () async {
        await registerStaleSession();

        var refreshCalls = 0;
        final refreshedPaths = <String>[];
        debugRefreshClientFactory = () => MockClient((request) async {
          refreshCalls++;
          refreshedPaths.add(request.url.path);
          await Future<void>.delayed(const Duration(milliseconds: 20));
          return http.Response(refreshSuccessBody(), 200);
        });

        final transports = <RecordingTransport>[];
        final inFlight = <Future<http.StreamedResponse>>[];
        for (var i = 0; i < 5; i++) {
          final transport = RecordingTransport();
          transports.add(transport);
          final client = createApiHttpClientWithInner(transport);
          final request = http.Request(
            'GET',
            Uri.parse('$abrahamTestApiUrl/v1/abraham/resource/$i'),
          );
          request.headers['Authorization'] = 'Bearer $staleAccessToken';
          inFlight.add(client.send(request));
        }

        final responses = await Future.wait(inFlight);

        expect(
          refreshCalls,
          1,
          reason:
              'o refresh token rotacionado é de uso único: 2 chamadas '
              'disparam o detector de reuso do backend e revogam a família '
              'inteira, deslogando o admin',
        );
        expect(refreshedPaths.single, refreshPath);
        expect(responses.map((r) => r.statusCode).toList(), everyElement(200));
        for (final transport in transports) {
          expect(transport.requests, hasLength(2));
          expect(
            transport.requests.last.headers['authorization'],
            'Bearer $freshAccessToken',
          );
        }
      },
    );

    test(
      'refresh recusado desloga localmente e as 5 requisições falham',
      () async {
        final session = await registerStaleSession();
        expect(session.isLoggedIn, isTrue);

        var refreshCalls = 0;
        debugRefreshClientFactory = () => MockClient((request) async {
          refreshCalls++;
          await Future<void>.delayed(const Duration(milliseconds: 20));
          return http.Response('{"success":false}', 401);
        });

        final inFlight = <Future<http.StreamedResponse>>[];
        for (var i = 0; i < 5; i++) {
          final client = createApiHttpClientWithInner(RecordingTransport());
          final request = http.Request(
            'GET',
            Uri.parse('$abrahamTestApiUrl/v1/abraham/resource/$i'),
          );
          request.headers['Authorization'] = 'Bearer $staleAccessToken';
          inFlight.add(client.send(request));
        }

        final responses = await Future.wait(inFlight);

        expect(refreshCalls, 1);
        expect(responses.map((r) => r.statusCode).toList(), everyElement(401));
        expect(
          session.isLoggedIn,
          isFalse,
          reason: 'refresh recusado pelo backend é sessão morta',
        );
      },
    );

    test(
      'um refresh que falhou libera o voo, e um 401 posterior tenta de novo',
      () async {
        await registerStaleSession();

        var refreshCalls = 0;
        var failNext = true;
        debugRefreshClientFactory = () => MockClient((request) async {
          refreshCalls++;
          if (failNext) return http.Response('boom', 500);
          return http.Response(refreshSuccessBody(), 200);
        });

        final firstTransport = RecordingTransport();
        final first = await createApiHttpClientWithInner(firstTransport).send(
          http.Request(
            'GET',
            Uri.parse('$abrahamTestApiUrl/v1/abraham/a'),
          ),
        );
        expect(first.statusCode, 401);
        expect(refreshCalls, 1);

        failNext = false;
        final secondTransport = RecordingTransport();
        final second = await createApiHttpClientWithInner(secondTransport).send(
          http.Request(
            'GET',
            Uri.parse('$abrahamTestApiUrl/v1/abraham/b'),
          ),
        );
        expect(
          second.statusCode,
          200,
          reason: 'o voo morto não pode ser reaproveitado',
        );
        expect(refreshCalls, 2);
      },
    );

    test(
      'multipart é repetível depois do refresh (o corpo é bufferizado)',
      () async {
        await registerStaleSession();

        debugRefreshClientFactory = () =>
            MockClient((_) async => http.Response(refreshSuccessBody(), 200));

        final transport = RecordingTransport();
        final request =
            http.MultipartRequest(
                'PUT',
                Uri.parse('$abrahamTestApiUrl/v1/abraham/account/avatar'),
              )
              ..headers['Authorization'] = 'Bearer $staleAccessToken'
              ..files.add(
                http.MultipartFile.fromString(
                  'file',
                  'conteudo-do-avatar',
                  filename: 'a.txt',
                ),
              );

        final response = await createApiHttpClientWithInner(
          transport,
        ).send(request);

        expect(response.statusCode, 200);
        expect(transport.requests, hasLength(2));
        expect(
          transport.requests.last.bodyAsLatin1,
          contains('conteudo-do-avatar'),
          reason:
              'um retry com corpo vazio gravaria nada e o servidor diria 200',
        );
        expect(
          transport.requests.last.headers['content-type'],
          transport.requests.first.headers['content-type'],
          reason: 'o boundary do multipart tem de sobreviver ao retry',
        );
      },
    );
  });
}
