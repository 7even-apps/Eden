import 'dart:convert';

DateTime? jwtExpiresAtUtc(String token) {
  final parts = token.split('.');
  if (parts.length != 3) return null;
  try {
    final payload = utf8.decode(
      base64Url.decode(base64Url.normalize(parts[1])),
    );
    final decoded = jsonDecode(payload);
    if (decoded is! Map<String, dynamic>) return null;
    final exp = decoded['exp'];
    if (exp is! num) return null;
    return DateTime.fromMillisecondsSinceEpoch(
      exp.toInt() * 1000,
      isUtc: true,
    );
  } catch (_) {
    return null;
  }
}

bool jwtExpiresWithin(String token, Duration leeway, DateTime nowUtc) {
  final exp = jwtExpiresAtUtc(token);
  if (exp == null) return true;
  return !exp.isAfter(nowUtc.add(leeway));
}
