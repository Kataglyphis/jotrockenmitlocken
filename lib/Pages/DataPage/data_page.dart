import 'package:material_ui/material_ui.dart';
import 'package:anthology/Pages/Footer/footer.dart';
import 'package:anthology/Pages/content_page.dart';
import 'package:anthology/Pages/data_page_entry.dart';
import 'package:anthology/app_attributes.dart';
import 'package:jotrockenmitlocken/l10n/app_localizations.dart';

/// The collections: quotations, books, films and games, and the browser's SQLite check.
class DataPage extends StatelessWidget {
  const DataPage({
    super.key,
    required this.appAttributes,
    required this.footer,
  });

  final AppAttributes appAttributes;
  final Footer footer;

  static const String _covers = 'packages/anthology/assets/images/Pages/Data';

  List<Widget> _entries(AppLocalizations l10n) => <Widget>[
    DataPageEntry(
      label: l10n.quotations,
      routerPath: '/quotations',
      imagePath: '$_covers/Quotes_cover.jpg',
      description: l10n.quotationsDescription,
      note: 'babbeln',
    ),
    DataPageEntry(
      label: l10n.books,
      routerPath: '/books',
      imagePath: '$_covers/Book_cover.jpg',
      description: l10n.booksDescription,
    ),
    DataPageEntry(
      label: l10n.films,
      routerPath: '/films',
      imagePath: '$_covers/Film_cover.jpg',
      description: l10n.filmsDescription,
      note: 'glotze',
    ),
    DataPageEntry(
      label: l10n.games,
      routerPath: '/games',
      imagePath: '$_covers/Spiele_cover.jpg',
      description: l10n.gamesDescription,
      note: 'Go rust',
    ),
    DataPageEntry(
      label: l10n.sqliteTest,
      routerPath: '/sqliteTest',
      icon: Icons.storage_outlined,
      description: l10n.sqliteTestDescription,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return ContentPage(
      appAttributes: appAttributes,
      footer: footer,
      title: l10n.data,
      intro: l10n.dataIntro,
      builder: (BuildContext context, _) => LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          const double gap = 24;
          final bool two = constraints.maxWidth >= 760;
          return Wrap(
            spacing: gap,
            runSpacing: 12,
            children: <Widget>[
              for (final Widget entry in _entries(l10n))
                SizedBox(
                  width: two
                      ? (constraints.maxWidth - gap) / 2
                      : constraints.maxWidth,
                  child: entry,
                ),
            ],
          );
        },
      ),
    );
  }
}
