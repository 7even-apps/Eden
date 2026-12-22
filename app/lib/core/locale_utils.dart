import 'package:flutter/widgets.dart';

Locale resolveSupportedLocale(Locale? locale, Iterable<Locale> supported) {
  if (locale == null) return const Locale('pt');
  for (final s in supported) {
    if (s.languageCode == locale.languageCode) return s;
  }
  return const Locale('pt');
}
