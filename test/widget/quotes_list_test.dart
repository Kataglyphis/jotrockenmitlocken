// Keep the `_test.dart` suffix: package:test discovers nothing else, so a rename silently drops the suite.
import 'dart:convert';

import 'package:anthology/Media/featured_quote.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jotrockenmitlocken/Pages/DataPage/QuotesPage/quotes_list.dart';
import 'package:material_ui/material_ui.dart';

class _Csv extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(utf8.encode('Autor,Zitat\r\nAda,Erst rechnen\r\n'));
}

void main() {
  testWidgets('the quotes page features a quote above its table', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          AnthologyLocalizations.delegate,
        ],
        home: Scaffold(
          body: SingleChildScrollView(
            child: QuotesList(
              entryRedirectText: 'Open',
              title: 'Quotations',
              description: 'Worth keeping',
              dataFilePath: 'assets/data/Zitate.csv',
              assetBundle: _Csv(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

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
