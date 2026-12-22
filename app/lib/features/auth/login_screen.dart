import 'package:eden/api/api_result.dart';
import 'package:eden/api/auth/auth_api.dart';
import 'package:eden/api/auth/auth_models.dart';
import 'package:eden/core/auth/auth_session.dart';
import 'package:eden/core/config/app_config.dart';
import 'package:eden/features/auth/external_sign_in.dart';
import 'package:eden/l10n/app_localizations.dart';
import 'package:eden/theme/eden_theme.dart';
import 'package:eden/widgets/eden_logo.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

typedef ExternalLoginCall =
    Future<ApiResult<LoginResponseData>> Function({
      required String provider,
      required String idToken,
      String? name,
    });

Future<ApiResult<LoginResponseData>> _defaultExternalLogin({
  required String provider,
  required String idToken,
  String? name,
}) => postExternalLogin(provider: provider, idToken: idToken, name: name);

bool get _appleSignInAvailableOnPlatform =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS);

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    required this.auth,
    super.key,
    this.externalSignIn = defaultExternalSignIn,
    this.externalLogin = _defaultExternalLogin,
    this.appleAvailable,
    this.googleConfigured,
  });

  final AuthSession auth;
  final ExternalSignInPort externalSignIn;
  final ExternalLoginCall externalLogin;
  final bool? appleAvailable;
  final bool? googleConfigured;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _busy = false;
  String? _errorText;

  bool get _appleAvailable =>
      widget.appleAvailable ?? _appleSignInAvailableOnPlatform;

  bool get _googleConfigured =>
      widget.googleConfigured ?? AppConfig.googleClientId.trim().isNotEmpty;

  Future<void> _signIn(
    Future<({String? idToken, String? name})> Function() obtain,
    String provider,
  ) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _errorText = null;
    });
    try {
      final credential = await obtain();
      if (!mounted) return;
      final idToken = credential.idToken;
      if (idToken == null || idToken.isEmpty) {
        setState(() => _busy = false);
        return;
      }
      final result = await widget.externalLogin(
        provider: provider,
        idToken: idToken,
        name: credential.name,
      );
      if (!mounted) return;
      final data = result.data;
      if (result.success && data != null) {
        await widget.auth.persistLogin(data);
        return;
      }
      setState(() {
        _busy = false;
        _errorText = l10n.loginErrorGeneric;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _errorText = l10n.loginErrorGeneric;
      });
    }
  }

  Future<void> _signInWithGoogle() async {
    if (!_googleConfigured) {
      setState(
        () => _errorText = AppLocalizations.of(
          context,
        ).loginGoogleNotConfigured,
      );
      return;
    }
    await _signIn(() async {
      final token = await widget.externalSignIn.obtainGoogleIdToken();
      return (idToken: token, name: null);
    }, 'Google');
  }

  Future<void> _signInWithApple() => _signIn(() async {
    final c = await widget.externalSignIn.obtainAppleCredential();
    return (idToken: c.idToken, name: c.displayName);
  }, 'Apple');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.palette;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 48,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 48),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: EdenSprout(size: 80),
                  ),
                  const SizedBox(height: 24),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: EdenWordmark(),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.appTagline,
                    style: EdenTheme.display(26, weight: 500).copyWith(
                      color: p.foreground,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.loginIntro,
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.4,
                      color: p.mutedForeground,
                    ),
                  ),
                  const SizedBox(height: 48),
                  if (_appleAvailable) ...[
                    _ProviderButton(
                      key: const Key('login-apple'),
                      asset: 'assets/images/login_apple.svg',
                      label: l10n.loginWithApple,
                      onPressed: _busy ? null : _signInWithApple,
                      tintIcon: true,
                    ),
                    const SizedBox(height: 12),
                  ],
                  _ProviderButton(
                    key: const Key('login-google'),
                    asset: 'assets/images/login_google.svg',
                    label: l10n.loginWithGoogle,
                    onPressed: _busy ? null : _signInWithGoogle,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 24,
                    child: Center(
                      child: _busy
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : null,
                    ),
                  ),
                  if (_errorText != null)
                    Text(
                      _errorText!,
                      key: const Key('login-error'),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: p.error, fontSize: 14),
                    ),
                  const SizedBox(height: 24),
                  Text(
                    l10n.loginTerms,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: p.mutedForeground),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProviderButton extends StatelessWidget {
  const _ProviderButton({
    required this.asset,
    required this.label,
    required this.onPressed,
    super.key,
    this.tintIcon = false,
  });

  final String asset;
  final String label;
  final VoidCallback? onPressed;
  final bool tintIcon;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return OutlinedButton(
      onPressed: onPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            asset,
            width: 20,
            height: 20,
            excludeFromSemantics: true,
            colorFilter: tintIcon
                ? ColorFilter.mode(p.foreground, BlendMode.srcIn)
                : null,
          ),
          const SizedBox(width: 12),
          Text(label),
        ],
      ),
    );
  }
}
