@TestOn('vm')
library;

import 'package:anthology_test_support/app_contracts.dart';
import 'package:flutter_test/flutter_test.dart'
    show TestOn, TestWidgetsFlutterBinding, setUp, tearDown;
import 'package:material_ui/material_ui.dart' show Brightness;
import 'package:jotrockenmitlocken/main.dart';

void main() {
  registerAppLayoutTests(
    app: () => const App(),
    routes: const <String>[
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
    ],
  );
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
