import 'dart:convert';

import 'package:eden/api/api_result.dart';
import 'package:http/http.dart' as http;

ApiResult<T> parseApiEnvelope<T>(
  http.Response response,
  T? Function(dynamic data)? decodeData,
) {
  final code = response.statusCode;
  final body = response.body.trim();
  if (body.isEmpty) {
    return ApiResult<T>(
      success: false,
      statusCode: code,
      messages: apiEmptyErrorBodyMessages(code),
    );
  }
  try {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      return ApiResult<T>(
        success: false,
        statusCode: code,
        transportError: 'Invalid JSON envelope.',
      );
    }
    final success = decoded['success'] as bool? ?? false;
    final sc = (decoded['statusCode'] as num?)?.toInt() ?? code;
    final messages = (decoded['messages'] as List<dynamic>?)
        ?.map((e) => e.toString())
        .toList();
    final dataRaw = decoded['data'];
    T? data;
    if (decodeData != null) {
      data = decodeData(dataRaw);
    }
    return ApiResult<T>(
      success: success,
      statusCode: sc,
      messages: messages,
      data: data,
    );
  } catch (e) {
    return ApiResult<T>(
      success: false,
      statusCode: code,
      transportError: e.toString(),
    );
  }
}
