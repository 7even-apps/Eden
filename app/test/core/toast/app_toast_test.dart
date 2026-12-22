import 'package:eden/core/toast/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toastification/toastification.dart';

void main() {
  testWidgets('AppToast methods show toasts and dismissAll runs', (
    tester,
  ) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        home: ToastificationWrapper(
          child: Builder(
            builder: (c) {
              context = c;
              return const Scaffold(body: SizedBox());
            },
          ),
        ),
      ),
    );

    AppToast.success('s', context);
    await tester.pump();
    AppToast.error('e', context);
    await tester.pump();
    AppToast.info('i', context);
    await tester.pump();
    AppToast.warning('w', context);
    await tester.pump();
    AppToast.dismissAll();
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
  });
}
