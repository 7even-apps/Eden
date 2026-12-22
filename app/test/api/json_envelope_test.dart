import 'package:eden/api/json_envelope.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

void main() {
  group('parseApiEnvelope', () {
    test('empty body returns failure with empty-body messages', () {
      final r = parseApiEnvelope<String>(http.Response('', 401), null);
      expect(r.success, isFalse);
      expect(r.statusCode, 401);
      expect(r.messages, isNotNull);
      expect(r.messages!.length, 2);
    });

    test('invalid JSON returns transportError', () {
      final r = parseApiEnvelope<int>(
        http.Response('not json', 200),
        (d) => d as int,
      );
      expect(r.success, isFalse);
      expect(r.transportError, isNotNull);
    });

    test('non-map JSON returns invalid envelope error', () {
      final r = parseApiEnvelope<String>(http.Response('"x"', 200), null);
      expect(r.success, isFalse);
      expect(r.transportError, contains('Invalid JSON envelope'));
    });

    test('decodes map and optional data', () {
      final r = parseApiEnvelope<String>(
        http.Response(
          '{"success":true,"statusCode":200,"data":"hello","messages":[]}',
          200,
        ),
        (data) => data as String?,
      );
      expect(r.success, isTrue);
      expect(r.statusCode, 200);
      expect(r.data, 'hello');
    });

    test('omitted success defaults to false', () {
      final r = parseApiEnvelope<void>(
        http.Response('{"statusCode":200}', 200),
        null,
      );
      expect(r.success, isFalse);
    });
  });
}
