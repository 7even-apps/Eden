import 'package:eden/api/http/trace_context.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TraceContext.newTraceparent', () {
    final regex = RegExp(r'^00-[0-9a-f]{32}-[0-9a-f]{16}-01$');

    test('matches W3C traceparent shape', () {
      for (var i = 0; i < 100; i++) {
        final tp = TraceContext.newTraceparent();
        expect(tp.length, 55, reason: 'expected 55 chars, got "$tp"');
        expect(regex.hasMatch(tp), isTrue, reason: 'not W3C shape: "$tp"');
      }
    });

    test('produces distinct trace + span IDs across calls', () {
      final ids = <String>{
        for (var i = 0; i < 50; i++) TraceContext.newTraceparent(),
      };
      expect(ids.length, 50);
    });
  });
}
