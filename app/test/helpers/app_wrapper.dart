import 'package:eden/l10n/app_localizations.dart';
import 'package:eden/theme/eden_theme.dart';
import 'package:flutter/material.dart';

Widget wrapForTest(Widget child, {ThemeData? theme}) => MaterialApp(
  theme: theme ?? EdenTheme.light(),
  locale: const Locale('pt'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: child,
);
