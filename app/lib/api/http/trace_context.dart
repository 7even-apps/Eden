import 'dart:math';

class TraceContext {
  TraceContext._();

  static final Random _rand = Random.secure();

  static String newTraceparent() {
    final traceId = _hex(16);
    final spanId = _hex(8);
    return '00-$traceId-$spanId-01';
  }

  static String _hex(int byteCount) {
    final buf = StringBuffer();
    for (var i = 0; i < byteCount; i++) {
      buf.write(_rand.nextInt(256).toRadixString(16).padLeft(2, '0'));
    }
    return buf.toString();
  }
}
