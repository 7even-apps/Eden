import 'dart:convert';

import 'package:eden/core/auth/jwt_expiry.dart';
import 'package:flutter_test/flutter_test.dart';

String _jwt(Map<String, dynamic> payload) {
  String part(Map<String, dynamic> m) =>
      base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');
  return '${part({'alg': 'RS256'})}.${part(payload)}.sig';
}

void main() {
  final now = DateTime.utc(2026, 12, 1, 12);
  final exp = now.add(const Duration(minutes: 5));
  final token = _jwt({'exp': exp.millisecondsSinceEpoch ~/ 1000});

  test('lê o exp do payload em UTC', () {
    expect(jwtExpiresAtUtc(token), exp);
  });

  test('fora da folga não expira', () {
    expect(jwtExpiresWithin(token, const Duration(seconds: 60), now), isFalse);
  });

  test('dentro da folga expira', () {
    expect(jwtExpiresWithin(token, const Duration(minutes: 5), now), isTrue);
  });

  test('token sem exp ou malformado conta como expirando', () {
    expect(jwtExpiresAtUtc(_jwt({'sub': 'x'})), isNull);
    expect(jwtExpiresWithin('opaque-token', Duration.zero, now), isTrue);
    expect(jwtExpiresWithin('a.%%%.c', Duration.zero, now), isTrue);
  });
}
