@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:anthology/Media/DataTable/anthology_table.dart';
import 'package:anthology/Media/DataTable/table_data.dart';
import 'package:anthology_test_support/app_contracts.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jotrockenmitlocken/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final TestWidgetsFlutterBinding binding =
      TestWidgetsFlutterBinding.ensureInitialized();
  final TestDefaultBinaryMessenger messenger = binding.defaultBinaryMessenger;
  setUp(() {
    // The app starts in the device's mode and language: dark shows the switch the contract taps, German has the longest words.
    binding.platformDispatcher
      ..platformBrightnessTestValue = Brightness.dark
      ..localesTestValue = const <Locale>[Locale('de')];
    // Only a deploy has the real lists in assets/data; with the samples it checks the same pages as a pull request.
    messenger.allMessagesHandler =
        (String channel, MessageHandler? handler, ByteData? message) {
          if (channel == 'flutter/assets') {
            final String key = utf8.decode(Uint8List.sublistView(message!));
            if (key.startsWith('assets/data/')) {
              return SynchronousFuture<ByteData?>(
                ByteData.sublistView(File('dummy_$key').readAsBytesSync()),
              );
            }
          }
          return handler == null
              ? messenger.delegate.send(channel, message)
              : handler(message);
        };
  });
  tearDown(() {
    binding.platformDispatcher.clearAllTestValues();
    messenger.allMessagesHandler = null;
  });

  // Without its file a page shows a short notice, which would pass every check below.
  testWidgets('each list stands on its page', (WidgetTester tester) async {
    rootBundle.clear();
    await tester.runAsync(() async {
      await tester.pumpWidget(const App());
      await Future<void>.delayed(const Duration(seconds: 1));
    });
    await tester.pump();
    for (final String route in const <String>[
      '/quotations',
      '/books',
      '/films',
      '/games',
    ]) {
      GoRouter.of(tester.element(find.byType(Scaffold).first)).go(route);
      await tester.pump();
      await tester.pump();
      expect(
        find.bySubtype<AnthologyTable<TableData>>(),
        findsOneWidget,
        reason: route,
      );
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });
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
    guidelines: true,
  );
  registerAppNavigationContract(
    app: () => const App(),
    navigationIndex: 1,
    route: '/aboutMe',
  );
}
