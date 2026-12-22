import 'package:eden/api/api_result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ApiResult.failureSummary prioriza transportError', () {
    const r = ApiResult<String>(
      success: false,
      statusCode: 0,
      messages: ['api msg'],
      transportError: 'network down',
    );
    expect(r.failureSummary, 'network down');
  });

  test('ApiResult.failureSummary usa messages sem transportError', () {
    const r = ApiResult<String>(
      success: false,
      statusCode: 400,
      messages: ['a', 'b'],
    );
    expect(r.failureSummary, 'a\nb');
  });

  test('apiEmptyErrorBodyMessages 401', () {
    final m = apiEmptyErrorBodyMessages(401);
    expect(m.length, 2);
    expect(m[0], contains('401'));
  });

  test('apiEmptyErrorBodyMessages 500', () {
    final m = apiEmptyErrorBodyMessages(500);
    expect(m.single, contains('500'));
  });
}
