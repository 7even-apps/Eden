import 'dart:io';

import 'package:eden/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppConfig.isLocalOnlyUrl', () {
    test('reconhece os hosts da máquina local', () {
      for (final url in [
        'https://localhost:7274',
        'https://127.0.0.1:7015',
        'http://0.0.0.0:8080',
        'https://10.0.2.2:7274',
      ]) {
        expect(AppConfig.isLocalOnlyUrl(url), isTrue, reason: url);
      }
    });

    test('aceita hosts remotos', () {
      for (final url in [
        'https://api.7even-app.com',
        'https://kairos-api-staging-abcde-uc.a.run.app',
      ]) {
        expect(AppConfig.isLocalOnlyUrl(url), isFalse, reason: url);
      }
    });

    test('não estoura com uma URL inválida', () {
      expect(AppConfig.isLocalOnlyUrl('isto nao e uma url'), isFalse);
    });
  });

  group('AppConfig.requireRemoteInRelease', () {
    test('em release, uma URL local falha alto citando a chave', () {
      expect(
        () => AppConfig.requireRemoteInRelease(
          AppConfig.defaultAbrahamApiUrl,
          'ABRAHAM_API_URL',
          isRelease: true,
        ),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            allOf(contains('ABRAHAM_API_URL'), contains('release')),
          ),
        ),
      );
    });

    test('em release, uma URL remota passa', () {
      const url = 'https://api.7even-app.com';
      expect(
        AppConfig.requireRemoteInRelease(
          url,
          'ABRAHAM_API_URL',
          isRelease: true,
        ),
        url,
      );
    });

    test('fora de release o default local passa (fluxo de dev)', () {
      expect(
        AppConfig.requireRemoteInRelease(
          AppConfig.defaultAbrahamApiUrl,
          'ABRAHAM_API_URL',
          isRelease: false,
        ),
        AppConfig.defaultAbrahamApiUrl,
      );
    });
  });

  group('defaults', () {
    test('defaultAbrahamApiUrl seria rejeitado em release', () {
      expect(AppConfig.isLocalOnlyUrl(AppConfig.defaultAbrahamApiUrl), isTrue);
    });
  });

  group('a trava está ligada nos getters', () {
    late final source = File(
      'lib/core/config/app_config.dart',
    ).readAsStringSync();

    test('só existe um caminho de resolução de URL de API', () {
      expect(
        '_rewriteLocalhostForAndroidEmulator('.allMatches(source).length,
        2,
        reason: 'URL de API resolvida fora de _resolveApiUrl (sem a trava)',
      );
    });

    test('esse caminho aplica a trava com kReleaseMode', () {
      expect(source, contains('isRelease: kReleaseMode'));
    });
  });
}
