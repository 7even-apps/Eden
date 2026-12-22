import 'package:eden/api/auth/auth_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LoginResponseData.tryFromJson', () {
    test('parse válido com sessionId string', () {
      final d = LoginResponseData.tryFromJson({
        'accessToken': 'at',
        'refreshToken': 'rt',
        'sessionId': '019d5607-1b8a-7a5e-9909-fe7d90805f21',
        'email': 'a@b.com',
        'userId': '019d5607-1b8a-7a5e-9909-fe7d90805f20',
        'tokenType': 'Bearer',
      });
      expect(d, isNotNull);
      expect(d!.accessToken, 'at');
      expect(d.refreshToken, 'rt');
      expect(d.sessionId, '019d5607-1b8a-7a5e-9909-fe7d90805f21');
      expect(d.email, 'a@b.com');
      expect(d.userId, '019d5607-1b8a-7a5e-9909-fe7d90805f20');
      expect(d.tokenType, 'Bearer');
    });

    test('aceita sessionId não-string (serialização numérica)', () {
      final d = LoginResponseData.tryFromJson({
        'accessToken': 'a',
        'refreshToken': 'r',
        'sessionId': 123,
      });
      expect(d, isNotNull);
      expect(d!.sessionId, '123');
    });

    test('retorna null sem accessToken', () {
      expect(
        LoginResponseData.tryFromJson({'refreshToken': 'r', 'sessionId': 's'}),
        isNull,
      );
    });

    test('retorna null sem refreshToken', () {
      expect(
        LoginResponseData.tryFromJson({'accessToken': 'a', 'sessionId': 's'}),
        isNull,
      );
    });

    test('retorna null com sessionId vazio', () {
      expect(
        LoginResponseData.tryFromJson({
          'accessToken': 'a',
          'refreshToken': 'r',
          'sessionId': '',
        }),
        isNull,
      );
    });

    test('TryFromJson_ReadsPolicyGate', () {
      final d = LoginResponseData.tryFromJson({
        'accessToken': 'a',
        'refreshToken': 'r',
        'sessionId': 's',
        'requiresPolicyReacceptance': true,
      });
      expect(d!.requiresPolicyReacceptance, isTrue);
    });
  });
}
