import 'package:eden/api/api_result.dart';
import 'package:eden/api/auth/auth_models.dart';
import 'package:eden/core/auth/auth_session.dart';
import 'package:eden/features/auth/external_sign_in.dart';
import 'package:eden/features/auth/login_screen.dart';
import 'package:eden/theme/eden_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_wrapper.dart';

class _FakeSignIn implements ExternalSignInPort {
  _FakeSignIn({this.googleToken, this.appleToken, this.error});

  final String? googleToken;
  final String? appleToken;
  final Exception? error;

  @override
  Future<String?> obtainGoogleIdToken() async {
    if (error != null) throw error!;
    return googleToken;
  }

  @override
  Future<({String? idToken, String? displayName})>
  obtainAppleCredential() async {
    if (error != null) throw error!;
    return (idToken: appleToken, displayName: 'Ana Silva');
  }
}

class _LoginCall {
  String? provider;
  String? idToken;
  String? name;
  int calls = 0;
}

ExternalLoginCall _loginReturning(
  ApiResult<LoginResponseData> result,
  _LoginCall record,
) => ({required provider, required idToken, name}) async {
  record
    ..calls += 1
    ..provider = provider
    ..idToken = idToken
    ..name = name;
  return result;
};

const _ok = ApiResult<LoginResponseData>(
  success: true,
  statusCode: 200,
  data: LoginResponseData(
    accessToken: 'eyJ.a.b',
    refreshToken: 'r',
    sessionId: 's',
  ),
);

const _fail = ApiResult<LoginResponseData>(success: false, statusCode: 401);

Widget _screen({
  required AuthSession auth,
  required ExternalSignInPort signIn,
  required ExternalLoginCall login,
  bool apple = true,
  bool googleConfigured = true,
}) => wrapForTest(
  LoginScreen(
    auth: auth,
    externalSignIn: signIn,
    externalLogin: login,
    appleAvailable: apple,
    googleConfigured: googleConfigured,
  ),
);

void main() {
  testWidgets('mostra a marca e os dois botões', (tester) async {
    await tester.pumpWidget(
      _screen(
        auth: AuthSession(),
        signIn: _FakeSignIn(),
        login: _loginReturning(_ok, _LoginCall()),
      ),
    );
    expect(find.text('eden'), findsOneWidget);
    expect(find.text('Suas plantas, bem cuidadas.'), findsOneWidget);
    expect(find.text('Entrar com Google'), findsOneWidget);
    expect(find.text('Entrar com Apple'), findsOneWidget);
  });

  testWidgets('sem Apple no aparelho, só o Google aparece', (tester) async {
    await tester.pumpWidget(
      _screen(
        auth: AuthSession(),
        signIn: _FakeSignIn(),
        login: _loginReturning(_ok, _LoginCall()),
        apple: false,
      ),
    );
    expect(find.byKey(const Key('login-apple')), findsNothing);
    expect(find.byKey(const Key('login-google')), findsOneWidget);
  });

  testWidgets('Google com sucesso grava a sessão', (tester) async {
    final auth = AuthSession();
    final record = _LoginCall();
    await tester.pumpWidget(
      _screen(
        auth: auth,
        signIn: _FakeSignIn(googleToken: 'google-token'),
        login: _loginReturning(_ok, record),
      ),
    );
    await tester.tap(find.byKey(const Key('login-google')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(record.provider, 'Google');
    expect(record.idToken, 'google-token');
    expect(auth.isLoggedIn, isTrue);
  });

  testWidgets('Apple envia o nome junto do token', (tester) async {
    final auth = AuthSession();
    final record = _LoginCall();
    await tester.pumpWidget(
      _screen(
        auth: auth,
        signIn: _FakeSignIn(appleToken: 'apple-token'),
        login: _loginReturning(_ok, record),
      ),
    );
    await tester.tap(find.byKey(const Key('login-apple')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(record.provider, 'Apple');
    expect(record.name, 'Ana Silva');
    expect(auth.isLoggedIn, isTrue);
  });

  testWidgets('cancelar o seletor não chama o Emet nem mostra erro', (
    tester,
  ) async {
    final record = _LoginCall();
    await tester.pumpWidget(
      _screen(
        auth: AuthSession(),
        signIn: _FakeSignIn(),
        login: _loginReturning(_ok, record),
      ),
    );
    await tester.tap(find.byKey(const Key('login-google')));
    await tester.pumpAndSettle();
    expect(record.calls, 0);
    expect(find.byKey(const Key('login-error')), findsNothing);
  });

  testWidgets('recusa do Emet mostra a mensagem genérica', (tester) async {
    final auth = AuthSession();
    await tester.pumpWidget(
      _screen(
        auth: auth,
        signIn: _FakeSignIn(googleToken: 't'),
        login: _loginReturning(_fail, _LoginCall()),
      ),
    );
    await tester.tap(find.byKey(const Key('login-google')));
    await tester.pumpAndSettle();
    expect(
      find.text('Não foi possível entrar agora. Tente de novo.'),
      findsOneWidget,
    );
    expect(auth.isLoggedIn, isFalse);
  });

  testWidgets('falha do plugin vira a mensagem genérica', (tester) async {
    await tester.pumpWidget(
      _screen(
        auth: AuthSession(),
        signIn: _FakeSignIn(error: Exception('plugin')),
        login: _loginReturning(_ok, _LoginCall()),
      ),
    );
    await tester.tap(find.byKey(const Key('login-apple')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login-error')), findsOneWidget);
  });

  testWidgets('Google sem client ID avisa e não abre o seletor', (
    tester,
  ) async {
    final record = _LoginCall();
    await tester.pumpWidget(
      _screen(
        auth: AuthSession(),
        signIn: _FakeSignIn(googleToken: 't'),
        login: _loginReturning(_ok, record),
        googleConfigured: false,
      ),
    );
    await tester.tap(find.byKey(const Key('login-google')));
    await tester.pump();
    expect(
      find.text('O login com Google ainda não foi configurado neste build.'),
      findsOneWidget,
    );
    expect(record.calls, 0);
  });

  testWidgets('renderiza no tema escuro', (tester) async {
    await tester.pumpWidget(
      wrapForTest(
        LoginScreen(
          auth: AuthSession(),
          externalSignIn: _FakeSignIn(),
          externalLogin: _loginReturning(_ok, _LoginCall()),
          appleAvailable: false,
          googleConfigured: true,
        ),
        theme: EdenTheme.dark(),
      ),
    );
    expect(find.text('Entrar com Google'), findsOneWidget);
  });
}
