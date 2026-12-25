// Keep the `_test.dart` suffix: package:test discovers nothing else, so a rename silently drops the suite.
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jotrockenmitlocken/Pages/ProjectsPage/repository_grid.dart';
import 'package:jotrockenmitlocken/Pages/UnderTheHood/engineering_stats.dart';
import 'package:jotrockenmitlocken/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

RepoStats _repo(
  String name,
  Map<String, int> languages, {
  String homepage = '',
}) => RepoStats(
  name: name,
  description: 'About $name',
  url: 'https://github.com/Kataglyphis/$name',
  homepage: homepage,
  pushedAt: DateTime.utc(2026, 12, 14),
  languages: languages,
  checksPassed: 1,
  checksFailed: 0,
);

final List<RepoStats> _repos = <RepoStats>[
  _repo('Alpha', <String, int>{'Python': 9, 'Shell': 1}),
  _repo('Beta', <String, int>{'C++': 5}, homepage: 'https://beta.example'),
  _repo('Gamma', <String, int>{'Python': 3}),
  _repo('Delta', <String, int>{}),
];

/// English, so the assertions hold on a German or French machine; [width] picks the number of columns.
Widget _host({double width = 1000}) => MaterialApp(
  locale: const Locale('en'),
  localizationsDelegates: <LocalizationsDelegate<dynamic>>[
    ...AppLocalizations.localizationsDelegates,
    AnthologyLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(
    body: SingleChildScrollView(
      child: Center(
        child: SizedBox(
          width: width,
          child: RepositoryGrid(repositories: _repos),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('each card copies its clone command, submodules included', (
    WidgetTester tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map<Object?, Object?>)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_host());
    final Finder buttons = find.byTooltip('Copy the git clone command');
    expect(buttons, findsNWidgets(_repos.length));
    await tester.tap(buttons.at(1));
    await tester.pump();
    expect(
      copied,
      'git clone --recurse-submodules https://github.com/Kataglyphis/Beta.git',
    );
    await tester.pump(const Duration(seconds: 3));
  });

  test('the main languages, the most common first, then by name', () {
    expect(RepositoryGrid.languagesOf(_repos), <String>['Python', 'C++']);
    expect(RepositoryGrid.mainLanguage(_repos.last), isNull);
  });

  testWidgets('a language chip narrows the cards and All brings them back', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_host());
    expect(find.text('4 repositories'), findsOneWidget);
    expect(find.text('Beta'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Python'));
    await tester.pumpAndSettle();
    expect(find.text('2 repositories'), findsOneWidget);
    expect(find.text('Alpha'), findsOneWidget);
    expect(find.text('Gamma'), findsOneWidget);
    expect(find.text('Beta'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.pumpAndSettle();
    expect(find.text('4 repositories'), findsOneWidget);
    expect(find.text('Delta'), findsOneWidget);
  });

  test('a search matches every word in name, description or languages', () {
    final RepoStats alpha = _repos.first;
    expect(RepositoryGrid.matches(alpha, ''), isTrue);
    expect(RepositoryGrid.matches(alpha, 'ALPHA'), isTrue);
    expect(RepositoryGrid.matches(alpha, 'about shell'), isTrue);
    expect(RepositoryGrid.matches(alpha, 'alpha beta'), isFalse);
  });

  testWidgets(
    'the search narrows the cards with the language chip, and its button clears it',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_host());
      await tester.enterText(find.byType(TextField), 'a');
      await tester.pumpAndSettle();
      expect(find.text('4 repositories'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'gam');
      await tester.pumpAndSettle();
      expect(find.text('1 repository'), findsOneWidget);
      expect(find.text('Gamma'), findsOneWidget);
      expect(find.text('Alpha'), findsNothing);

      await tester.tap(find.widgetWithText(ChoiceChip, 'C++'));
      await tester.pumpAndSettle();
      expect(find.text('0 repositories'), findsOneWidget);

      await tester.tap(find.byTooltip('Clear the search'));
      await tester.pumpAndSettle();
      expect(find.text('1 repository'), findsOneWidget);
      expect(find.text('Beta'), findsOneWidget);
    },
  );

  testWidgets('three cards share a row on a laptop and stack on a phone', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_host());
    expect(
      tester.getTopLeft(find.text('Alpha')).dy,
      tester.getTopLeft(find.text('Gamma')).dy,
    );

    await tester.pumpWidget(_host(width: 360));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Beta')).dy,
      greaterThan(tester.getTopLeft(find.text('Alpha')).dy),
    );
  });

  testWidgets('its buttons are large enough to tap', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_host());
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    handle.dispose();
  });

  testWidgets(
    'only a repository with a docs site shows a documentation button',
    (WidgetTester tester) async {
      await tester.pumpWidget(_host());
      await tester.pumpAndSettle();
      final Finder docs = find.widgetWithText(TextButton, 'Documentation');
      expect(docs, findsOneWidget);
      expect(
        find
            .ancestor(of: docs, matching: find.byType(Column))
            .evaluate()
            .any(
              (Element e) => find
                  .descendant(
                    of: find.byWidget(e.widget),
                    matching: find.text('Beta'),
                  )
                  .evaluate()
                  .isNotEmpty,
            ),
        isTrue,
      );
    },
  );
}
