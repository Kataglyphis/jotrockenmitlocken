@TestOn('vm')
library;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jotrockenmitlocken/Widgets/stroke_capture.dart';
import 'package:jotrockenmitlocken/Pages/DigitPage/digit_challenge.dart';
import 'package:jotrockenmitlocken/main.dart';

/// [count] frames, then real time for the net's asset to load.
Future<void> _settle(WidgetTester tester, [int count = 20]) async {
  for (int i = 0; i < count; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 300)),
  );
  await tester.pump();
}

/// Taps [target] after scrolling it to the middle, clear of the app bar and a phone's bottom navigation bar.
Future<void> _tapCentred(WidgetTester tester, Finder target) async {
  await Scrollable.ensureVisible(tester.element(target), alignment: 0.5);
  await _settle(tester);
  await tester.tap(target);
  await _settle(tester);
}

void main() {
  // rootBundle keeps each load's future; one made under an earlier test's fake clock never completes in the next.
  setUp(rootBundle.clear);

  testWidgets(
    'Ctrl+Z takes back a stroke, Delete clears the pad and ? lists the keys',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.runAsync(() async {
        await tester.pumpWidget(const App());
        await Future<void>.delayed(const Duration(seconds: 1));
      });
      await _settle(tester);
      GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/neurons');
      await _settle(tester, 60);
      expect(find.text('?'), findsOneWidget);

      Future<void> stroke() async {
        await tester.drag(find.byType(StrokeCapture), const Offset(0, 120));
        await _settle(tester);
      }

      await stroke();
      expect(find.text('?'), findsNothing);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await _settle(tester);
      expect(find.text('?'), findsOneWidget);

      await stroke();
      await stroke();
      await tester.sendKeyEvent(LogicalKeyboardKey.delete);
      await _settle(tester);
      expect(find.text('?'), findsOneWidget);

      await stroke();
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await _settle(tester);
      expect(find.text('?'), findsOneWidget);

      // ? and the keyboard button open the sheet of shortcuts.
      Future<void> close() async {
        expect(find.byType(AlertDialog), findsOneWidget);
        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextButton),
          ),
        );
        await _settle(tester);
        expect(find.byType(AlertDialog), findsNothing);
      }

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.slash, character: '?');
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await _settle(tester);
      await close();
      await tester.tap(find.byIcon(Icons.keyboard_outlined));
      await _settle(tester);
      await close();

      await tester.pumpWidget(const SizedBox());
      await _settle(tester, 60);
    },
  );

  for (final (double width, double textScale) in <(double, double)>[
    (1280, 1),
    (360, 2),
  ]) {
    testWidgets(
      'the game starts, skips to another digit and ends (${width.toInt()} px, text ×$textScale)',
      (WidgetTester tester) async {
        tester.view.physicalSize = Size(width, 1400);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher
          ..textScaleFactorTestValue = textScale
          // The language with the longest words.
          ..localesTestValue = const <Locale>[Locale('de')];
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        await tester.runAsync(() async {
          await tester.pumpWidget(const App());
          await Future<void>.delayed(const Duration(seconds: 1));
        });
        await _settle(tester);
        GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/neurons');
        await _settle(tester, 60);
        // The net loads off the fake clock.
        for (int i = 0; i < 20; i++) {
          if (find.byIcon(Icons.emoji_events_outlined).evaluate().isNotEmpty) {
            break;
          }
          await _settle(tester);
        }

        await _tapCentred(tester, find.byIcon(Icons.emoji_events_outlined));
        expect(find.byType(ChallengeBar), findsOneWidget);
        final ChallengeBar bar = tester.widget(find.byType(ChallengeBar));
        final int first = bar.challenge.target;
        // An example on the pad never scores, whichever digit is asked for.
        for (int i = 0; i < 10; i++) {
          await _tapCentred(tester, find.byIcon(Icons.auto_fix_high_outlined));
          expect(find.text('?'), findsNothing, reason: 'example $i drew');
        }
        expect(bar.challenge.score, 0);

        await _tapCentred(tester, find.text('Überspringen'));
        expect(bar.challenge.target, isNot(first));
        expect(tester.takeException(), isNull);

        await _tapCentred(tester, find.byIcon(Icons.close));
        expect(find.byType(ChallengeBar), findsNothing);

        await tester.pumpWidget(const SizedBox());
        await _settle(tester, 60);
      },
    );
  }
}
