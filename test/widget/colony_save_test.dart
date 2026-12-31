@TestOn('vm')
library;

import 'package:anthology/Media/Files/file_actions.dart';
import 'package:anthology_test_support/fake_file_actions.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jotrockenmitlocken/main.dart';

void main() {
  testWidgets('the colony saves its field as a PNG', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final FakeFileActions actions = FakeFileActions();
    await tester.runAsync(() async {
      await tester.pumpWidget(
        FileActionsScope(actions: actions, child: const App()),
      );
      await Future<void>.delayed(const Duration(seconds: 1));
    });
    for (int i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/colony');
    for (int i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }

    final Finder button = find.byIcon(Icons.image_outlined);
    await tester.ensureVisible(button);
    await tester.pump();
    await tester.tap(button);
    // The picture is drawn and encoded off the test's fake clock.
    for (int i = 0; i < 20 && actions.savedBytes.isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
    }

    expect(actions.savedBytes, hasLength(1));
    final saved = actions.savedBytes.single;
    expect(saved.filename, 'colony.png');
    expect(saved.mimeType, 'image/png');
    expect(saved.bytes.sublist(0, 4), <int>[0x89, 0x50, 0x4E, 0x47]);

    // S saves too, as the button's tooltip says.
    await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
    for (int i = 0; i < 20 && actions.savedBytes.length < 2; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
    }
    expect(actions.savedBytes, hasLength(2));

    await tester.pumpWidget(const SizedBox());
    for (int i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  });
}
