import 'package:eden/core/locale_utils.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('resolveSupportedLocale falls back to pt when locale is null', () {
    expect(
      resolveSupportedLocale(null, const [Locale('en'), Locale('pt')]),
      const Locale('pt'),
    );
  });

  test('resolveSupportedLocale matches supported languageCode', () {
    expect(
      resolveSupportedLocale(const Locale('en', 'US'), const [
        Locale('en'),
        Locale('pt'),
      ]),
      const Locale('en'),
    );
  });

  test('resolveSupportedLocale falls back when code not supported', () {
    expect(
      resolveSupportedLocale(const Locale('de'), const [
        Locale('en'),
        Locale('pt'),
      ]),
      const Locale('pt'),
    );
  });
}
