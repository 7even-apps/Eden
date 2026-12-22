// coverage:ignore-file — Google Sign In SDK; exercised on device builds with OAuth config.
import 'package:eden/core/config/app_config.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

bool _initialized = false;
String? _googleSignInConfigKey;

Future<void> _ensureInitialized() async {
  final webId = AppConfig.googleClientId.trim();
  final iosId = AppConfig.googleIosClientId.trim();
  final isIos = defaultTargetPlatform == TargetPlatform.iOS;
  final key = '$webId|$iosId|$isIos';
  if (_initialized) {
    if (_googleSignInConfigKey != key) {
      debugPrint(
        'google_sign_in: config changed at runtime but plugin only allows '
        'initialize() once — using the original config.',
      );
    }
    return;
  }
  final iosClient = iosId.isNotEmpty ? iosId : webId;
  await GoogleSignIn.instance.initialize(
    serverClientId: webId.isEmpty ? null : webId,
    clientId: isIos && iosClient.isNotEmpty ? iosClient : null,
  );
  _googleSignInConfigKey = key;
  _initialized = true;
}

Future<String?> obtainGoogleIdToken() async {
  await _ensureInitialized();
  try {
    final account = await GoogleSignIn.instance.authenticate(
      scopeHint: const ['email', 'openid'],
    );
    return account.authentication.idToken;
  } on GoogleSignInException catch (e) {
    if (e.code == GoogleSignInExceptionCode.canceled ||
        e.code == GoogleSignInExceptionCode.interrupted ||
        e.code == GoogleSignInExceptionCode.uiUnavailable) {
      return null;
    }
    rethrow;
  }
}
