import 'package:eden/api/auth/auth_api.dart';
import 'package:eden/api/auth/auth_models.dart';
import 'package:eden/core/auth/auth_token_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class AuthSession extends ChangeNotifier {
  String? _access;
  String? _refresh;
  String? _sessionId;
  String? _userId;
  String? _userEmail;
  bool _requiresPolicyReacceptance = false;
  bool hydrated = false;

  String? get accessToken => _access;

  String? get refreshToken => _refresh;

  String? get userId => _userId;

  String? get userEmail => _userEmail;

  String? get sessionId => _sessionId;

  bool get requiresPolicyReacceptance => _requiresPolicyReacceptance;

  bool get isLoggedIn =>
      (_access?.isNotEmpty ?? false) &&
      (_refresh?.isNotEmpty ?? false) &&
      (_sessionId?.isNotEmpty ?? false);

  Future<void> hydrate() async {
    final t = await AuthTokenStorage.read();
    if (t != null) {
      _access = t.accessToken;
      _refresh = t.refreshToken;
      _sessionId = t.sessionId;
      _userId = t.userId;
      _userEmail = t.userEmail;
      _requiresPolicyReacceptance = t.requiresPolicyReacceptance;
    } else {
      _clearInMemory();
    }
    hydrated = true;
    notifyListeners();
  }

  Future<void> persistLogin(LoginResponseData data) async {
    _access = data.accessToken;
    _refresh = data.refreshToken;
    _sessionId = data.sessionId;
    _userId = data.userId;
    _userEmail = data.email;
    _requiresPolicyReacceptance = data.requiresPolicyReacceptance ?? false;
    await AuthTokenStorage.write(
      LoginTokens(
        accessToken: data.accessToken,
        refreshToken: data.refreshToken,
        sessionId: data.sessionId,
        userId: data.userId,
        userEmail: data.email,
        requiresPolicyReacceptance: _requiresPolicyReacceptance,
      ),
    );
    notifyListeners();
  }

  Future<void> markPolicyReacceptanceRequired() async {
    if (_requiresPolicyReacceptance) return;
    _requiresPolicyReacceptance = true;
    if (await AuthTokenStorage.hasPersistedSession()) {
      await AuthTokenStorage.writeRequiresPolicyReacceptance(value: true);
    }
    notifyListeners();
  }

  Future<void> clearPolicyReacceptanceRequired() async {
    if (!_requiresPolicyReacceptance) return;
    _requiresPolicyReacceptance = false;
    await AuthTokenStorage.writeRequiresPolicyReacceptance(value: false);
    notifyListeners();
  }

  Future<void> updateTokens({
    required String accessToken,
    required String refreshToken,
    required String sessionId,
    bool? requiresPolicyReacceptance,
  }) async {
    _access = accessToken;
    _refresh = refreshToken;
    _sessionId = sessionId;
    if (requiresPolicyReacceptance != null) {
      _requiresPolicyReacceptance = requiresPolicyReacceptance;
    }
    await AuthTokenStorage.write(
      LoginTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
        sessionId: sessionId,
        userId: _userId,
        userEmail: _userEmail,
        requiresPolicyReacceptance: _requiresPolicyReacceptance,
      ),
    );
    notifyListeners();
  }

  Future<void> signOutLocalOnly() async {
    await AuthTokenStorage.clear();
    _clearInMemory();
    notifyListeners();
  }

  Future<void> signOut({http.Client? httpClient}) async {
    final token = _access;
    final sid = _sessionId;
    if (token != null && sid != null) {
      await postRevokeSession(
        accessToken: token,
        sessionId: sid,
        httpClient: httpClient,
      );
    }
    await signOutLocalOnly();
  }

  void _clearInMemory() {
    _access = null;
    _refresh = null;
    _sessionId = null;
    _userId = null;
    _userEmail = null;
    _requiresPolicyReacceptance = false;
  }
}
