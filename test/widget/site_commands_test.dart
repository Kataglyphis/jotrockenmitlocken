// Keep the `_test.dart` suffix: package:test discovers nothing else, so a rename silently drops the suite.
import 'package:anthology/Media/Files/file_actions.dart';
import 'package:anthology/Widgets/CommandPalette/command_palette.dart';
import 'package:anthology_test_support/fake_file_actions.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jotrockenmitlocken/CommandPalette/site_commands.dart';
import 'package:jotrockenmitlocken/Pages/UnderTheHood/engineering_stats.dart';
import 'package:jotrockenmitlocken/Pages/UnderTheHood/under_the_hood_page.dart';
import 'package:jotrockenmitlocken/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

RepoStats _repo(String name, String description, Map<String, int> langs) =>
    RepoStats(
      name: name,
      description: description,
      url: 'https://github.com/Kataglyphis/$name',
      pushedAt: DateTime.utc(2026, 12, 14),
      languages: langs,
      checksPassed: 1,
      checksFailed: 0,
    );

void main() {
  testWidgets(
    'the palette finds a repository by name, language or description',
    (WidgetTester tester) async {
      late List<PaletteCommand> commands;
      final GoRouter router = GoRouter(
        routes: <RouteBase>[
          GoRoute(path: '/', builder: (_, _) => const SizedBox()),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            ...AppLocalizations.localizationsDelegates,
            AnthologyLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (BuildContext context) {
              commands = siteCommands(
                context,
                router: router,
                blogEntries: const [],
                socialLinks: const {},
                repositories: <RepoStats>[
                  _repo('OxidANT', 'Best practices for Rust', <String, int>{
                    'Rust': 9,
                  }),
                  _repo(
                    'ModelANT',
                    'ML models, built from pinned sources',
                    <String, int>{'Python': 3},
                  ),
                ],
              );
              return const SizedBox();
            },
          ),
        ),
      );
      List<String> find(String query) => filterCommands(
        commands,
        query,
      ).map((PaletteCommand c) => c.title).toList();
      expect(find('oxid'), <String>['OxidANT']);
      expect(find('python'), <String>['ModelANT']);
      expect(find('pinned sources'), <String>['ModelANT']);
      expect(
        commands.firstWhere((PaletteCommand c) => c.title == 'OxidANT').detail,
        'Repository on GitHub',
      );
    },
  );

  testWidgets('the palette opens a document as its Open button would', (
    WidgetTester tester,
  ) async {
    late List<PaletteCommand> commands;
    final FakeFileActions actions = FakeFileActions();
    final GoRouter router = GoRouter(
      routes: <RouteBase>[
        GoRoute(path: '/', builder: (_, _) => const SizedBox()),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: <LocalizationsDelegate<dynamic>>[
          ...AppLocalizations.localizationsDelegates,
          AnthologyLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: FileActionsScope(
          actions: actions,
          child: Scaffold(
            body: Builder(
              builder: (BuildContext context) {
                commands = siteCommands(
                  context,
                  router: router,
                  blogEntries: const [],
                  socialLinks: const {},
                );
                return const SizedBox();
              },
            ),
          ),
        ),
      ),
    );
    expect(
      filterCommands(commands, 'cv').map((PaletteCommand c) => c.title),
      containsAll(<String>['CV, German', 'CV, English']),
    );
    final PaletteCommand cv = filterCommands(commands, 'cv german').single;
    expect(cv.detail, 'PDF, 47 KB');
    expect(filterCommands(commands, 'master').single.detail, 'PDF, 47 MB');
    cv.run();
    await tester.pump();
    expect(actions.opened, <String>[
      'assets/documents/cv/CV_Jonas_Heinle_german.pdf',
    ]);
  });

  test('the stats are read once and shared', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    final Future<EngineeringStats> first = loadEngineeringStats();
    expect(loadEngineeringStats(), same(first));
    first.ignore();
  });

  testWidgets('the palette switches the theme and offers the other languages', (
    WidgetTester tester,
  ) async {
    late List<PaletteCommand> commands;
    final List<Object> calls = <Object>[];
    final GoRouter router = GoRouter(
      routes: <RouteBase>[
        GoRoute(path: '/', builder: (_, _) => const SizedBox()),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: <LocalizationsDelegate<dynamic>>[
          ...AppLocalizations.localizationsDelegates,
          AnthologyLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (BuildContext context) {
            commands = siteCommands(
              context,
              router: router,
              blogEntries: const [],
              socialLinks: const {},
              switches: (
                useLightMode: false,
                setLightMode: calls.add,
                languages: const <String>['de', 'en', 'fr'],
                setLanguage: calls.add,
              ),
            );
            return const SizedBox();
          },
        ),
      ),
    );

    final PaletteCommand theme = filterCommands(commands, 'light').single;
    expect(theme.title, 'Switch to light mode');
    theme.run();
    expect(calls, <Object>[true]);

    expect(filterCommands(commands, 'language').map((c) => c.title), <String>[
      'Deutsch',
      'Français',
    ]);
    filterCommands(commands, 'français').single.run();
    expect(calls, <Object>[true, 2]);
  });
}
