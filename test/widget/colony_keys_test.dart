@TestOn('vm')
library;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jotrockenmitlocken/Pages/ColonyPage/colony_page.dart';
import 'package:jotrockenmitlocken/l10n/app_localizations.dart';
import 'package:jotrockenmitlocken/main.dart';

/// [count] frames, then real time for the scent picture's decode, which is what updates the food count.
Future<void> _frames(WidgetTester tester, int count) async {
  for (int i = 0; i < count; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 200)),
  );
  await tester.pump();
}

void main() {
  testWidgets(
    'Space runs and pauses the colony, R starts it again, Ctrl+R does not',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.runAsync(() async {
        await tester.pumpWidget(const App());
        await Future<void>.delayed(const Duration(seconds: 1));
      });
      await _frames(tester, 10);
      GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/colony');
      await _frames(tester, 30);
      final AppLocalizations l10n = AppLocalizations.of(
        tester.element(find.byType(ColonyPage)),
      )!;
      expect(find.byIcon(Icons.pause), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(find.byIcon(Icons.play_arrow), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(find.byIcon(Icons.pause), findsOneWidget);

      // W switches to walls and back; 1, 2 and 4 pick the speed.
      ColonyTool tool() => tester
          .widget<SegmentedButton<ColonyTool>>(
            find.byType(SegmentedButton<ColonyTool>),
          )
          .selected
          .single;
      int speed() => tester
          .widget<SegmentedButton<int>>(find.byType(SegmentedButton<int>).first)
          .selected
          .single;
      await tester.sendKeyEvent(LogicalKeyboardKey.keyW);
      await tester.pump();
      expect(tool(), ColonyTool.wall);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyE);
      await tester.pump();
      expect(tool(), ColonyTool.erase);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyW);
      await tester.pump();
      expect(tool(), ColonyTool.wall);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyW);
      await tester.pump();
      expect(tool(), ColonyTool.food);
      await tester.sendKeyEvent(LogicalKeyboardKey.digit2);
      await tester.pump();
      expect(speed(), 2);

      await tester.tap(find.text('4×'));
      await _frames(tester, 400);
      expect(find.text(l10n.colonyDelivered(0)), findsNothing);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyR);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
      expect(find.text(l10n.colonyDelivered(0)), findsNothing);

      // A focused button keeps Space for itself: the start-again button starts the colony over, still running.
      Focus.of(tester.element(find.text(l10n.colonyReset))).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(find.text(l10n.colonyDelivered(0)), findsOneWidget);
      expect(find.byIcon(Icons.pause), findsOneWidget);

      FocusManager.instance.primaryFocus?.unfocus();
      await _frames(tester, 400);
      expect(find.text(l10n.colonyDelivered(0)), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyR);
      await tester.pump();
      expect(find.text(l10n.colonyDelivered(0)), findsOneWidget);
      expect(find.byIcon(Icons.play_arrow), findsOneWidget);

      // ? (Shift and the key that types it) and the keyboard button both open the sheet of shortcuts.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.slash, character: '?');
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await _frames(tester, 30);
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text(l10n.colonySave), findsNWidgets(2));
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextButton),
        ),
      );
      await _frames(tester, 30);
      expect(find.byType(AlertDialog), findsNothing);
      final Finder button = find.byIcon(Icons.keyboard_outlined);
      await tester.ensureVisible(button);
      await tester.pump();
      await tester.tap(button);
      await _frames(tester, 30);
      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextButton),
        ),
      );
      await _frames(tester, 30);

      await tester.pumpWidget(const SizedBox());
      await _frames(tester, 60);
    },
  );
}
