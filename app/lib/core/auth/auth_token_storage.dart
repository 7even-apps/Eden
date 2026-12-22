import 'package:eden/core/auth/secure_key_value_store.dart';
import 'package:flutter/foundation.dart';

class AuthTokenStorage {
  AuthTokenStorage._();

  static const accessKey = 'eden_access_token';
  static const refreshKey = 'eden_refresh_token';
  static const sessionIdKey = 'eden_session_id';
  static const userIdKey = 'eden_user_id';
  static const userEmailKey = 'eden_user_email';
  static const requiresPolicyReacceptanceKey =
      'eden_requires_policy_reacceptance';

  static const _sessionKeys = <String>[
    accessKey,
    refreshKey,
    sessionIdKey,
    userIdKey,
    userEmailKey,
    requiresPolicyReacceptanceKey,
  ];

  static const _flagTrue = '1';

  static SecureKeyValueStore _store = const FlutterSecureKeyValueStore();

  @visibleForTesting
  static SecureKeyValueStore get storeForTesting => _store;

  @visibleForTesting
  static set storeForTesting(SecureKeyValueStore store) => _store = store;

  @visibleForTesting
  static void resetStoreForTesting() {
    _store = const FlutterSecureKeyValueStore();
  }

  static Future<void> write(LoginTokens tokens) async {
    await _store.write(accessKey, tokens.accessToken);
    await _store.write(refreshKey, tokens.refreshToken);
    await _store.write(sessionIdKey, tokens.sessionId);
    await _writeOptional(userIdKey, tokens.userId);
    await _writeOptional(userEmailKey, tokens.userEmail);
    await _writeFlag(
      requiresPolicyReacceptanceKey,
      value: tokens.requiresPolicyReacceptance,
    );
  }

  static Future<void> _writeOptional(String key, String? value) async {
    final trimmed = value?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      await _store.write(key, trimmed);
    } else {
      await _store.delete(key);
    }
  }

  static Future<void> _writeFlag(String key, {required bool value}) async {
    if (value) {
      await _store.write(key, _flagTrue);
    } else {
      await _store.delete(key);
    }
  }

  static Future<void> writeRequiresPolicyReacceptance({
    required bool value,
  }) => _writeFlag(requiresPolicyReacceptanceKey, value: value);

  static Future<bool> hasPersistedSession() async {
    final access = await _store.read(accessKey);
    return access != null && access.isNotEmpty;
  }

  static Future<void> clear() async {
    for (final key in _sessionKeys) {
      await _store.delete(key);
    }
  }

  static Future<LoginTokens?> read() async {
    final a = await _store.read(accessKey);
    final r = await _store.read(refreshKey);
    final s = await _store.read(sessionIdKey);
    if (a == null ||
        a.isEmpty ||
        r == null ||
        r.isEmpty ||
        s == null ||
        s.isEmpty) {
      return null;
    }
    return LoginTokens(
      accessToken: a,
      refreshToken: r,
      sessionId: s,
      userId: await _store.read(userIdKey),
      userEmail: await _store.read(userEmailKey),
      requiresPolicyReacceptance:
          await _store.read(requiresPolicyReacceptanceKey) == _flagTrue,
    );
  }
}

class LoginTokens {
  const LoginTokens({
    required this.accessToken,
    required this.refreshToken,
    required this.sessionId,
    this.userId,
    this.userEmail,
    this.requiresPolicyReacceptance = false,
  });

  final String accessToken;
  final String refreshToken;
  final String sessionId;
  final String? userId;
  final String? userEmail;
  final bool requiresPolicyReacceptance;
}
