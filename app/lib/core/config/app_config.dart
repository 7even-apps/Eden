import 'package:eden/core/config/runtime_host.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  AppConfig._();

  static String _normalizeBaseUrl(String v) =>
      v.trim().replaceAll(RegExp(r'/$'), '');

  static String _rewriteLocalhostForAndroidEmulator(String url) {
    if (!isAndroidDeviceHost) return url;
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasAuthority) return url;
    final host = uri.host.toLowerCase();
    if (host != 'localhost' && host != '127.0.0.1') return url;
    return uri.replace(host: '10.0.2.2').toString();
  }

  static String _fromEnv(String key) {
    if (!dotenv.isInitialized) return '';
    final v = dotenv.env[key];
    if (v == null || v.trim().isEmpty) return '';
    return v.trim();
  }

  static const Set<String> _localOnlyHosts = {
    'localhost',
    '127.0.0.1',
    '0.0.0.0',
    '10.0.2.2',
  };

  @visibleForTesting
  static bool isLocalOnlyUrl(String url) {
    final host = Uri.tryParse(url)?.host.toLowerCase();
    return host != null && _localOnlyHosts.contains(host);
  }

  @visibleForTesting
  static String requireRemoteInRelease(
    String url,
    String defineKey, {
    required bool isRelease,
  }) {
    if (!isRelease || !isLocalOnlyUrl(url)) return url;
    throw StateError(
      'A URL de API resolveu para "$url" — a máquina local — em um build de '
      'release. Builde com --dart-define=$defineKey=https://<host> apontando '
      'para o ambiente correto (staging ou produção).',
    );
  }

  static String _resolveApiUrl({
    required String define,
    required String key,
    required String fallback,
  }) {
    var candidate = define.trim();
    if (candidate.isEmpty) candidate = _fromEnv(key);
    if (candidate.isEmpty) candidate = fallback;
    return requireRemoteInRelease(
      _rewriteLocalhostForAndroidEmulator(_normalizeBaseUrl(candidate)),
      key,
      isRelease: kReleaseMode,
    );
  }

  static String get abrahamApiUrl => _resolveApiUrl(
    define: const String.fromEnvironment('ABRAHAM_API_URL'),
    key: 'ABRAHAM_API_URL',
    fallback: defaultAbrahamApiUrl,
  );

  static const String defaultAbrahamApiUrl = 'https://localhost:7015';

  static String get emetApiUrl => _resolveApiUrl(
    define: const String.fromEnvironment('EMET_API_URL'),
    key: 'EMET_API_URL',
    fallback: defaultEmetApiUrl,
  );

  static const String defaultEmetApiUrl = 'https://localhost:7017';

  static String get appApplicationCode {
    const fromDefine = String.fromEnvironment('APP_APPLICATION_CODE');
    if (fromDefine.isNotEmpty) return fromDefine.trim();
    final fromFile = _fromEnv('APP_APPLICATION_CODE');
    if (fromFile.isNotEmpty) return fromFile;
    return 'eden-mobile';
  }

  static String get googleClientId {
    const d = String.fromEnvironment('GOOGLE_CLIENT_ID');
    if (d.isNotEmpty) return d.trim();
    return _fromEnv('GOOGLE_CLIENT_ID');
  }

  static String get googleIosClientId {
    const d = String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');
    if (d.isNotEmpty) return d.trim();
    return _fromEnv('GOOGLE_IOS_CLIENT_ID');
  }

  static String get appleClientId {
    const d = String.fromEnvironment('APPLE_CLIENT_ID');
    if (d.isNotEmpty) return d.trim();
    return _fromEnv('APPLE_CLIENT_ID');
  }

  static String debugSummary() =>
      'API=$abrahamApiUrl Emet=$emetApiUrl app=$appApplicationCode';
}
