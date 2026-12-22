class LoginResponseData {
  const LoginResponseData({
    required this.accessToken,
    required this.refreshToken,
    required this.sessionId,
    this.email,
    this.userId,
    this.tokenType,
    this.requiresPolicyReacceptance,
  });

  final String accessToken;
  final String refreshToken;
  final String sessionId;
  final String? email;
  final String? userId;
  final String? tokenType;

  final bool? requiresPolicyReacceptance;

  static LoginResponseData? tryFromJson(Map<String, dynamic> map) {
    final access = map['accessToken'] as String?;
    final refresh = map['refreshToken'] as String?;
    final sessionRaw = map['sessionId'];
    if (access == null ||
        access.isEmpty ||
        refresh == null ||
        refresh.isEmpty ||
        sessionRaw == null) {
      return null;
    }
    final sessionId = sessionRaw is String ? sessionRaw : sessionRaw.toString();
    if (sessionId.isEmpty) return null;
    return LoginResponseData(
      accessToken: access,
      refreshToken: refresh,
      sessionId: sessionId,
      email: map['email'] as String?,
      userId: map['userId']?.toString(),
      tokenType: map['tokenType'] as String?,
      requiresPolicyReacceptance: map['requiresPolicyReacceptance'] as bool?,
    );
  }
}
