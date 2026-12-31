// Keep the `_test.dart` suffix: package:test discovers nothing else, so a rename silently drops the suite.
import 'dart:convert';

import 'package:anthology/Media/DataTable/anthology_table.dart';
import 'package:anthology/Media/DataTable/csv_collection.dart';
import 'package:anthology/Media/DataTable/table_data.dart';
import 'package:anthology/Media/featured_quote.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:anthology/my_two_cents_config.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jotrockenmitlocken/Pages/DataPage/collections.dart';
import 'package:jotrockenmitlocken/l10n/app_localizations.dart';
import 'package:jotrockenmitlocken/l10n/app_localizations_en.dart';
import 'package:material_ui/material_ui.dart';

class _Csv extends CachingAssetBundle {
  _Csv(this.text);

  final String text;

  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(utf8.encode(text));
}

MyTwoCentsConfig _review(String mediaTitle, String route) =>
    MyTwoCentsConfig.fromJsonFile(<String, dynamic>{
      'routingName': route,
      'filePath': 'review.md',
      'imageDir': 'images',
      'mediaTitle': mediaTitle,
      'fileBaseDir': 'files/',
    });

/// Shows [collection] over a file that holds [csv].
Future<void> _show(
  WidgetTester tester,
  CsvCollection collection,
  String csv,
) async {
  tester.view.physicalSize = const Size(1200, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final GoRouter router = GoRouter(
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (_, _) => Scaffold(
          body: SingleChildScrollView(
            child: CsvCollectionList(
              collection: collection,
              assetBundle: _Csv(csv),
            ),
          ),
        ),
      ),
      GoRoute(path: '/dune', builder: (_, _) => const Text('about Dune')),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MaterialApp.router(
      locale: const Locale('en'),
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        AnthologyLocalizations.delegate,
      ],
      routerConfig: router,
    ),
  );
  await tester.pumpAndSettle();
}

/// The table's rows in the order shown; a link stands as its route.
List<List<String>> _rows(WidgetTester tester) => <List<String>>[
  for (final TableData row
      in tester
          .state<AnthologyTableState<TableData>>(
            find.bySubtype<AnthologyTable<TableData>>(),
          )
          .sortedRows())
    row.getCells(),
];

void main() {
  final AppLocalizations texts = AppLocalizationsEn();
  final List<MyTwoCentsConfig> reviews = <MyTwoCentsConfig>[
    _review('Dune', '/dune'),
  ];

  for (final (
        String name,
        CsvCollection collection,
        String csv,
        (String, String) heading,
        List<double> widths,
        List<List<String>> rows,
      )
      in <
        (
          String,
          CsvCollection,
          String,
          (String, String),
          List<double>,
          List<List<String>>,
        )
      >[
        (
          'the quotations stand in quote marks, in the order of the file',
          quotesCollection,
          'Autor,Zitat\r\nBoole,Wahr\r\nAda,Erst rechnen\r\n',
          (texts.quotations, texts.quotationsDescription),
          <double>[0.2, 0.65],
          <List<String>>[
            <String>['Boole', '»Wahr«'],
            <String>['Ada', '»Erst rechnen«'],
          ],
        ),
        (
          'a reviewed book leads, and co-authors stand apart',
          booksCollection(reviews),
          'Titel,Autor,ISBN,Comment\r\nEmma,Jane Austen,1,\r\nDune,"Frank Herbert,A. N. Other",2,not shown\r\n',
          (texts.books, texts.booksDescription),
          <double>[0.35, 0.25, 0.2, 0.2],
          <List<String>>[
            <String>['Dune', 'Frank Herbert, A. N. Other', '2', '/dune'],
            <String>['Emma', 'Jane Austen', '1', ''],
          ],
        ),
        (
          'the films keep the order of the file, and genres stand apart',
          filmsCollection,
          'Name,Genre,Schauspieler,Sonstiges\r\nHeat,Action;Krimi,Al Pacino,\r\nAlien,Horror,Sigourney Weaver,1979\r\n',
          (texts.films, texts.filmsDescription),
          <double>[0.35, 0.3, 0.2, 0.15],
          <List<String>>[
            <String>['Heat', 'Action, Krimi', 'Al Pacino', ''],
            <String>['Alien', 'Horror', 'Sigourney Weaver', '1979'],
          ],
        ),
        (
          'a reviewed game leads',
          gamesCollection(reviews),
          'Name,Entwickler,Comment\r\nGothic 1,Piranha Bytes,\r\nDune,Cryo,\r\n',
          (texts.games, texts.gamesDescription),
          <double>[0.3, 0.3, 0.3],
          <List<String>>[
            <String>['Dune', 'Cryo', '/dune'],
            <String>['Gothic 1', 'Piranha Bytes', ''],
          ],
        ),
      ]) {
    testWidgets(name, (WidgetTester tester) async {
      await _show(tester, collection, csv);
      final (String title, String description) = heading;
      expect(find.text(title), findsOneWidget);
      expect(find.text('$description \u{1F63A}'), findsOneWidget);
      expect(
        tester
            .widget<AnthologyTable<TableData>>(
              find.bySubtype<AnthologyTable<TableData>>(),
            )
            .spacing,
        widths,
      );
      expect(_rows(tester), rows);

      final Finder link = find.widgetWithText(TextButton, 'Read more');
      expect(
        link,
        rows.first.last == '/dune' ? findsOneWidget : findsNothing,
        reason: 'only a row with a review links to one',
      );
      if (rows.first.last == '/dune') {
        await tester.tap(link);
        await tester.pumpAndSettle();
        expect(find.text('about Dune'), findsOneWidget);
      }
    });
  }

  testWidgets('the quotes page features a quote above its table', (
    WidgetTester tester,
  ) async {
    await _show(
      tester,
      quotesCollection,
      'Autor,Zitat\r\nAda,Erst rechnen\r\n',
    );

    final Finder card = find.byType(FeaturedQuote);
    expect(
      find.descendant(of: card, matching: find.text('»Erst rechnen«')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('— Ada')),
      findsOneWidget,
    );
    expect(
      tester.getTopLeft(card).dy,
      lessThan(tester.getTopLeft(find.text('Autor')).dy),
    );
  });
}
