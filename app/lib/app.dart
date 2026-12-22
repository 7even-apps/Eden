import 'package:eden/api/http/api_http_client.dart';
import 'package:eden/core/auth/auth_session.dart';
import 'package:eden/core/locale_utils.dart';
import 'package:eden/core/toast/toastification_margin.dart';
import 'package:eden/features/auth/login_screen.dart';
import 'package:eden/features/home/home_screen.dart';
import 'package:eden/l10n/app_localizations.dart';
import 'package:eden/theme/eden_theme.dart';
import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';

class EdenApp extends StatefulWidget {
  const EdenApp({super.key, this.auth, this.loginBuilder});

  final AuthSession? auth;
  final Widget Function(AuthSession auth)? loginBuilder;

  @override
  State<EdenApp> createState() => _EdenAppState();
}

class _EdenAppState extends State<EdenApp> {
  late final AuthSession _auth;

  @override
  void initState() {
    super.initState();
    _auth = widget.auth ?? AuthSession();
    setApiHttpClientAuthSession(_auth);
    _auth.addListener(_onAuthChanged);
    if (!_auth.hydrated) _auth.hydrate();
  }

  void _onAuthChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    super.dispose();
  }

  Widget _home() {
    if (!_auth.hydrated) return const _BootstrapScreen();
    if (_auth.isLoggedIn) return HomeScreen(auth: _auth);
    return widget.loginBuilder?.call(_auth) ?? LoginScreen(auth: _auth);
  }

  @override
  Widget build(BuildContext context) {
    return ToastificationWrapper(
      config: edenToastificationConfig(),
      child: MaterialApp(
        onGenerateTitle: (ctx) => AppLocalizations.of(ctx).appTitle,
        debugShowCheckedModeBanner: false,
        theme: EdenTheme.light(),
        darkTheme: EdenTheme.dark(),
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        localeResolutionCallback: resolveSupportedLocale,
        home: _home(),
      ),
    );
  }
}

class _BootstrapScreen extends StatelessWidget {
  const _BootstrapScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
