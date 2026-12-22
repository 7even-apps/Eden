import 'package:eden/core/toast/toastification_margin.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('edenToastificationMargin top alignment uses top padding', (
    tester,
  ) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(padding: EdgeInsets.all(20)),
          child: Builder(
            builder: (c) {
              ctx = c;
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
    final m = edenToastificationMargin(ctx, Alignment.topCenter);
    expect(m.top, 28);
  });

  testWidgets(
    'edenToastificationMargin bottom alignment uses bottom padding',
    (tester) async {
      late BuildContext ctx;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(padding: EdgeInsets.only(bottom: 10)),
            child: Builder(
              builder: (c) {
                ctx = c;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      final m = edenToastificationMargin(ctx, Alignment.bottomCenter);
      expect(m.bottom, 22);
    },
  );

  testWidgets('edenToastificationMargin center uses horizontal symmetric', (
    tester,
  ) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Builder(
          builder: (c) {
            ctx = c;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    final m = edenToastificationMargin(ctx, Alignment.center);
    expect(m, const EdgeInsets.symmetric(horizontal: 12));
  });
}
