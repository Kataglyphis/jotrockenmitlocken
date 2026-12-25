@TestOn('vm')
library;

import 'package:anthology/Media/Markdown/markdown_page.dart' show bundledAssets;
import 'package:anthology_test_support/app_contracts.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart'
    show TestOn, TestWidgetsFlutterBinding, setUp, setUpAll, tearDown;
import 'package:material_ui/material_ui.dart' show Brightness, Size;
import 'package:jotrockenmitlocken/main.dart';

void main() {
  const List<String> routes = <String>[
    '/landingPage',
    '/aboutMe',
    '/data',
    '/documents',
    '/projects',
    '/underTheHood',
    '/neurons',
    '/colony',
    '/privacyPolicy',
    '/openSourceLicenses',
    '/aiBlog',
    '/sqliteTest',
    '/quotations',
    '/books',
    '/films',
    '/games',
    '/blockEntries',
  ];
  registerAppLayoutTests(app: () => const App(), routes: routes);
  registerAppLayoutTests(
    app: () => const App(),
    // Without the skill "C": the contrast check takes the blurred edge of one thin letter for its colour.
    routes: <String>[
      for (final String route in routes)
        if (route != '/aboutMe') route,
    ],
    cases: const <(Size, double)>[],
    guidelines: true,
  );
  // A file read under an earlier test's clock never arrives in the next test, which would check a spinner.
  setUpAll(bundledAssets);
  setUp(rootBundle.clear);
  // The app starts in the device's mode; the contract taps the switch a dark start shows.
  setUp(
    () =>
        TestWidgetsFlutterBinding
                .instance
                .platformDispatcher
                .platformBrightnessTestValue =
            Brightness.dark,
  );
  tearDown(
    TestWidgetsFlutterBinding
        .instance
        .platformDispatcher
        .clearPlatformBrightnessTestValue,
  );
  registerAppNavigationContract(
    app: () => const App(),
    navigationIndex: 1,
    route: '/aboutMe',
  );
}
