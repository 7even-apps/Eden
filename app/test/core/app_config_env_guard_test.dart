import 'package:eden/core/config/app_config.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('lê a URL sem o env carregado, em vez de lançar', () {
    dotenv.clean();
    expect(dotenv.isInitialized, isFalse);

    expect(
      () => AppConfig.abrahamApiUrl,
      returnsNormally,
      reason: 'um leitor de configuração não pode derrubar o app',
    );
    expect(AppConfig.abrahamApiUrl, AppConfig.defaultAbrahamApiUrl);
  });

  test('o arquivo de env, quando carregado, ganha do default', () {
    dotenv.clean();
    dotenv.loadFromString(envString: 'ABRAHAM_API_URL=https://exemplo.test');

    expect(AppConfig.abrahamApiUrl, 'https://exemplo.test');
  });
}
