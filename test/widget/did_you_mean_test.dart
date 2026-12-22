@TestOn('vm')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jotrockenmitlocken/Pages/ColonyPage/colony_page.dart';
import 'package:jotrockenmitlocken/main.dart';

Future<void> _settle(WidgetTester tester) async {
  for (int i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 200)),
  );
  await tester.pump();
}

void main() {
  testWidgets('a mistyped address offers the page that was meant', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await tester.pumpWidget(const App());
      await Future<void>.delayed(const Duration(seconds: 1));
    });
    await _settle(tester);
    final GoRouter router = GoRouter.of(
      tester.element(find.byType(Scaffold).first),
    );

    router.go('/colonie');
    await _settle(tester);
    expect(find.textContaining('/colony'), findsOneWidget);
    await tester.tap(
      find
          .ancestor(
            of: find.textContaining('/colony'),
            matching: find.byWidgetPredicate(
              (Widget w) => w is ButtonStyleButton,
            ),
          )
          .first,
    );
    await _settle(tester);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/colony');
    expect(find.byType(ColonyPage), findsOneWidget);

    router.go('/xyz');
    await _settle(tester);
    expect(find.textContaining('/colony'), findsNothing);
  });
}
