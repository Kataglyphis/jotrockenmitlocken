import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jotrockenmitlocken/CommandPalette/command_palette.dart';
import 'package:jotrockenmitlocken/Pages/HomePage/solar_position.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('sun position', () {
    test('at solar noon on the June solstice the sun is south and high', () {
      // Greenwich, 12:00 UTC is close to solar noon (the equation of time is about -2 minutes then).
      final SunAngles s = sunAngles(DateTime.utc(2026, 6, 21, 12, 2), 49, 0);
      expect(s.elevation, closeTo(90 - 49 + 23.44, 0.6));
      expect(s.azimuth, closeTo(180, 2));
    });

    test('at midnight the sun is below the horizon, to the north', () {
      final SunAngles s = sunAngles(DateTime.utc(2026, 12, 21), 49, 0);
      expect(s.elevation, lessThan(-60));
      expect((s.azimuth - 360).abs() < 5 || s.azimuth < 5, isTrue);
    });

    test('the morning sun rises in the east', () {
      final SunAngles s = sunAngles(DateTime.utc(2026, 3, 20, 6, 30), 49, 0);
      expect(s.elevation, closeTo(4.5, 2));
      expect(s.azimuth, closeTo(95, 5));
    });

    test('the disc puts north up, east left and the horizon on the rim', () {
      expect(sunInDisc((elevation: 90, azimuth: 0)), Offset.zero);
      final Offset south = sunInDisc((elevation: 0, azimuth: 180));
      expect(south.dx, closeTo(0, 1e-9));
      expect(south.dy, closeTo(1, 1e-9));
      final Offset east = sunInDisc((elevation: 45, azimuth: 90));
      expect(east.dx, closeTo(-0.5, 1e-9));
      expect(sunInDisc((elevation: -30, azimuth: 0)).distance, greaterThan(1));
    });

    test('the time zone gives 15 degrees of longitude per hour', () {
      expect(placeFromTimeZone(const Duration(hours: 1)).longitude, 15);
      expect(placeFromTimeZone(const Duration(hours: -5)).longitude, -75);
      expect(placeFromTimeZone(Duration.zero).latitude, 49);
    });
  });

  group('palette search', () {
    final List<String> ran = <String>[];
    PaletteCommand c(String title, [List<String> keywords = const []]) =>
        PaletteCommand(
          title: title,
          icon: Icons.circle,
          keywords: keywords,
          run: () => ran.add(title),
        );
    final List<PaletteCommand> all = <PaletteCommand>[
      c('Über mich', <String>['about', 'whoami']),
      c('Dokumente', <String>['cv', 'lebenslauf']),
      c('Bücher'),
      c('AI Spielwiese', <String>['blog']),
    ];

    test('an empty query keeps every command in order', () {
      expect(filterCommands(all, '  '), all);
    });

    test('every word must match title or keywords, any case', () {
      expect(filterCommands(all, 'CV').map((e) => e.title), <String>[
        'Dokumente',
      ]);
      expect(filterCommands(all, 'blog spiel').single.title, 'AI Spielwiese');
      expect(filterCommands(all, 'blog cv'), isEmpty);
    });

    test('a title that starts with the query comes first', () {
      final List<PaletteCommand> cmds = <PaletteCommand>[
        c('Lizenzen', <String>['bücher']),
        c('Bücher'),
      ];
      expect(filterCommands(cmds, 'bü').first.title, 'Bücher');
    });

    testWidgets('Ctrl+K opens it, typing filters, Enter runs, Escape closes', (
      WidgetTester tester,
    ) async {
      ran.clear();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CommandPalette(
              commands: (_) => all,
              texts: (_) =>
                  PaletteTexts(hint: 'Go to', noMatch: (q) => 'none: $q'),
              child: const Text('page'),
            ),
          ),
        ),
      );
      expect(find.text('Go to'), findsNothing);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(find.text('Go to'), findsOneWidget);
      expect(find.text('Bücher'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'xyz');
      await tester.pump();
      expect(find.text('none: xyz'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'lebenslauf');
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(ran, <String>['Dokumente']);
      expect(find.text('Go to'), findsNothing);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();
      expect(find.text('Go to'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Go to'), findsNothing);
      expect(find.text('page'), findsOneWidget);
    });

    testWidgets('arrow keys move the selection that Enter runs', (
      WidgetTester tester,
    ) async {
      ran.clear();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CommandPalette(
              commands: (_) => all,
              texts: (_) => PaletteTexts(hint: 'Go to', noMatch: (q) => q),
              child: Builder(
                builder: (BuildContext context) => TextButton(
                  onPressed: () => CommandPalette.open(context),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(ran, <String>['Bücher']);
    });
  });
}
