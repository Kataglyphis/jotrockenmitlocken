// A Chrome test serves no app assets to rootBundle, so the site starts on the VM only.
@TestOn('vm')
library;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jotrockenmitlocken/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // A file read under an earlier test's clock never arrives in the next.
  setUp(rootBundle.clear);

  for (final (List<Locale> browser, String language)
      in const <(List<Locale>, String)>[
        (<Locale>[Locale('fr', 'CA'), Locale('en')], 'fr'),
        (<Locale>[Locale('es'), Locale('en', 'GB'), Locale('de')], 'en'),
        (<Locale>[Locale('ja')], 'de'),
      ]) {
    testWidgets('a browser with $browser opens the site in $language', (
      WidgetTester tester,
    ) async {
      tester.platformDispatcher.localesTestValue = browser;
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await tester.runAsync(() async {
        await tester.pumpWidget(const App());
        await Future<void>.delayed(const Duration(seconds: 1));
      });
      await tester.pump();

      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).locale,
        Locale(language),
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
    });
  }
}
