import 'package:anthology/Media/DataTable/csv_collection.dart';
import 'package:anthology/Media/featured_quote.dart';
import 'package:anthology/my_two_cents_config.dart';
import 'package:jotrockenmitlocken/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

AppLocalizations _l10n(BuildContext context) => AppLocalizations.of(context)!;

/// The quotations in their quote marks, with the day's one above them.
final CsvCollection quotesCollection = CsvCollection(
  dataFilePath: 'assets/data/Zitate.csv',
  titleBuilder: (BuildContext context) => _l10n(context).quotations,
  descriptionBuilder: (BuildContext context) =>
      '${_l10n(context).quotationsDescription} \u{1F63A}',
  columns: <CsvColumn>[
    const CsvColumn(width: 0.2),
    CsvColumn(width: 0.65, format: (String quote) => '»$quote«'),
  ],
  headerBuilder: (_, List<List<String>> rows) => FeaturedQuote(
    quotes: <({String text, String author})>[
      for (final [String author, String text] in rows)
        (text: text, author: author),
    ],
  ),
);

/// The books read; the ones with a review lead.
CsvCollection booksCollection(List<MyTwoCentsConfig> reviews) => CsvCollection(
  dataFilePath: 'assets/data/Buecherliste_gelesen.csv',
  titleBuilder: (BuildContext context) => _l10n(context).books,
  descriptionBuilder: (BuildContext context) =>
      '${_l10n(context).booksDescription} \u{1F63A}',
  columns: <CsvColumn>[
    const CsvColumn(width: 0.35),
    CsvColumn(
      width: 0.25,
      format: (String authors) => authors.replaceAll(RegExp(r',(?=\S)'), ', '),
    ),
    const CsvColumn(width: 0.2),
    CsvColumn.review(width: 0.2, reviews: reviews),
  ],
  sortedBy: 3,
);

/// The films and series watched.
final CsvCollection filmsCollection = CsvCollection(
  dataFilePath: 'assets/data/Filmliste_gesehen.csv',
  titleBuilder: (BuildContext context) => _l10n(context).films,
  descriptionBuilder: (BuildContext context) =>
      '${_l10n(context).filmsDescription} \u{1F63A}',
  columns: <CsvColumn>[
    const CsvColumn(width: 0.35),
    CsvColumn(
      width: 0.3,
      format: (String genres) => genres.replaceAll(';', ', '),
    ),
    const CsvColumn(width: 0.2),
    const CsvColumn(width: 0.15),
  ],
);

/// The games played; the ones with a review lead.
CsvCollection gamesCollection(List<MyTwoCentsConfig> reviews) => CsvCollection(
  dataFilePath: 'assets/data/Spiele.csv',
  titleBuilder: (BuildContext context) => _l10n(context).games,
  descriptionBuilder: (BuildContext context) =>
      '${_l10n(context).gamesDescription} \u{1F63A}',
  columns: <CsvColumn>[
    const CsvColumn(width: 0.3),
    const CsvColumn(width: 0.3),
    CsvColumn.review(width: 0.3, reviews: reviews),
  ],
  sortedBy: 2,
);
