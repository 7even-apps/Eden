import 'package:eden/api/auth/auth_models.dart';
import 'package:eden/core/auth/auth_session.dart';
import 'package:eden/features/home/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_wrapper.dart';

void main() {
  testWidgets('mostra o jardim vazio e sai pelo menu', (tester) async {
    await dotenv.load(fileName: 'assets/env/env.example');
    dotenv.env['EMET_API_URL'] = 'http://127.0.0.1:9';
    final auth = AuthSession();
    await tester.runAsync(
      () => auth.persistLogin(
        const LoginResponseData(
          accessToken: 'no-dot-token',
          refreshToken: 'r',
          sessionId: 's',
        ),
      ),
    );
    await tester.pumpWidget(wrapForTest(HomeScreen(auth: auth)));
    expect(find.text('Meu jardim'), findsOneWidget);
    expect(find.text('Seu jardim ainda está vazio'), findsOneWidget);

    await tester.tap(find.byKey(const Key('home-menu')));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('home-sign-out')));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();
    expect(auth.isLoggedIn, isFalse);
  });
}
