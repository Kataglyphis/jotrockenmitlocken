@TestOn('vm')
library;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jotrockenmitlocken/Widgets/stroke_capture.dart';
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

void main() {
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
}
