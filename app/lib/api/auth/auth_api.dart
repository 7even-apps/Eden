import 'dart:convert';

import 'package:eden/api/api_result.dart';
import 'package:eden/api/auth/auth_models.dart';
import 'package:eden/api/http/api_http_client.dart';
import 'package:eden/core/config/app_config.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:http/http.dart' as http;

String clientPlatformHeader() {
  if (kIsWeb) return 'web';
  switch (defaultTargetPlatform) {
    case TargetPlatform.iOS:
      return 'ios';
    case TargetPlatform.macOS:
      return 'macos';
    default:
      return 'android';
  }
}

Map<String, String> _baseHeaders({String? authorizationBearer}) {
  final h = <String, String>{
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  final t = authorizationBearer?.trim();
  if (t != null && t.contains('.')) {
    h['Authorization'] = 'Bearer $t';
  }
  return h;
}

ApiResult<LoginResponseData> _parseLoginEnvelope(
  http.Response response,
  String bodyTrimmed,
) {
  if (bodyTrimmed.isEmpty && response.statusCode >= 400) {
    return ApiResult<LoginResponseData>(
      success: false,
      statusCode: response.statusCode,
      messages: apiEmptyErrorBodyMessages(response.statusCode),
    );
  }

  late Map<String, dynamic> map;
  try {
    final decoded = jsonDecode(
      bodyTrimmed.isEmpty ? response.body : bodyTrimmed,
    );
    if (decoded is! Map<String, dynamic>) {
      return ApiResult<LoginResponseData>(
        success: false,
        statusCode: response.statusCode,
        messages: const [],
        transportError:
            'Resposta não é um objeto JSON (HTTP ${response.statusCode}).',
      );
    }
    map = decoded;
  } catch (e) {
    final snippet = response.body.length > 280
        ? '${response.body.substring(0, 280)}…'
        : response.body;
    return ApiResult<LoginResponseData>(
      success: false,
      statusCode: response.statusCode,
      messages: const [],
      transportError:
          'JSON inválido (HTTP ${response.statusCode}): $e\n$snippet',
    );
  }

  final apiSuccess = map['success'] as bool? ?? false;
  final statusCode =
      (map['statusCode'] as num?)?.toInt() ?? response.statusCode;
  final messages = (map['messages'] as List<dynamic>?)
      ?.map((e) => e.toString())
      .toList();
  final dataRaw = map['data'];
  LoginResponseData? data;
  if (dataRaw is Map<String, dynamic>) {
    data = LoginResponseData.tryFromJson(dataRaw);
  }
  final ok =
      apiSuccess &&
      response.statusCode >= 200 &&
      response.statusCode < 300 &&
      data != null;
  return ApiResult<LoginResponseData>(
    success: ok,
    statusCode: statusCode,
    messages: messages,
    data: data,
  );
}

Future<ApiResult<LoginResponseData>> postExternalLogin({
  required String provider,
  required String idToken,
  String? name,
  String? clientPlatform,
  bool rememberMe = true,
  Duration timeout = const Duration(seconds: 20),
  http.Client? httpClient,
}) async {
  final ownsClient = httpClient == null;
  final client = httpClient ?? createApiHttpClient();
  try {
    final uri = Uri.parse(
      '${AppConfig.emetApiUrl}/v1/emet/auth/external',
    );
    final map = <String, dynamic>{
      'provider': provider,
      'applicationCode': AppConfig.appApplicationCode,
      'idToken': idToken,
      'rememberMe': rememberMe,
    };
    final n = name?.trim();
    if (n != null && n.isNotEmpty) {
      map['name'] = n;
    }
    final headers = _baseHeaders();
    headers['X-Client-Platform'] = clientPlatform ?? clientPlatformHeader();
    final response = await client
        .post(uri, headers: headers, body: jsonEncode(map))
        .timeout(timeout);
    final trimmed = response.body.trim();
    return _parseLoginEnvelope(response, trimmed);
  } catch (e) {
    return ApiResult<LoginResponseData>(
      success: false,
      statusCode: 0,
      messages: const [],
      transportError: e.toString(),
    );
  } finally {
    if (ownsClient) client.close();
  }
}

Future<ApiResult<LoginResponseData>> postRefreshToken({
  required String refreshToken,
  required http.Client httpClient,
  Duration timeout = const Duration(seconds: 15),
}) async {
  try {
    final uri = Uri.parse('${AppConfig.emetApiUrl}/v1/emet/auth/refresh');
    final response = await httpClient
        .post(
          uri,
          headers: _baseHeaders(),
          body: jsonEncode({
            'refreshToken': refreshToken,
            'applicationCode': AppConfig.appApplicationCode,
          }),
        )
        .timeout(timeout);
    return _parseLoginEnvelope(response, response.body.trim());
  } catch (e) {
    return ApiResult<LoginResponseData>(
      success: false,
      statusCode: 0,
      messages: const [],
      transportError: e.toString(),
    );
  }
}

Future<void> postRevokeSession({
  required String accessToken,
  required String sessionId,
  Duration timeout = const Duration(seconds: 10),
  http.Client? httpClient,
}) async {
  final ownsClient = httpClient == null;
  final client = httpClient ?? createApiHttpClient();
  try {
    final uri = Uri.parse(
      '${AppConfig.emetApiUrl}/v1/emet/auth/sessions/revoke',
    );
    final body = jsonEncode({'sessionId': sessionId});
    await client
        .post(
          uri,
          headers: _baseHeaders(authorizationBearer: accessToken),
          body: body,
        )
        .timeout(timeout);
  } catch (_) {
  } finally {
    if (ownsClient) client.close();
  }
}
