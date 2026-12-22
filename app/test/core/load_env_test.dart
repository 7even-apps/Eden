import 'package:eden/core/config/load_env.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loadAppEnv completes and exposes expected keys', () async {
    await loadAppEnv();
    expect(dotenv.env['ABRAHAM_API_URL'], isNotEmpty);
    expect(dotenv.env['APP_APPLICATION_CODE'], isNotEmpty);
  });
}
