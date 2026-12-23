import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:anthology/Media/Files/file.dart';
import 'package:anthology/Media/Files/file_actions.dart';
import 'package:anthology/Pages/Footer/default_footer_pages.dart';
import 'package:anthology/Url/browser_helper.dart';
import 'package:anthology/Url/external_link_config.dart';
import 'package:anthology/blog_page_config.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:anthology/Widgets/CommandPalette/command_palette.dart';
import 'package:anthology/Widgets/CommandPalette/shared_commands.dart';
import 'package:jotrockenmitlocken/Pages/DocumentsPage/documents_page.dart';
import 'package:jotrockenmitlocken/Pages/UnderTheHood/engineering_stats.dart';
import 'package:jotrockenmitlocken/l10n/app_localizations.dart';

/// Every page of the site and the external profiles, as palette commands in the current language.
List<PaletteCommand> siteCommands(
  BuildContext context, {
  required GoRouter router,
  required List<BlogPageConfig> blogEntries,
  required Map<String, ExternalLinkConfig> socialLinks,
  List<RepoStats> repositories = const <RepoStats>[],
  PaletteSwitches? switches,
}) {
  final AppLocalizations l10n = AppLocalizations.of(context)!;
  final AnthologyLocalizations shared = AnthologyLocalizations.of(context)!;
  PaletteCommand page(
    String title,
    IconData icon,
    String route, [
    List<String> keywords = const <String>[],
  ]) => pageCommand(router, title, icon, route, keywords);

  return <PaletteCommand>[
    page(l10n.homepage, Icons.house_outlined, '/landingPage', <String>[
      'home',
      'start',
    ]),
    page(l10n.aboutme, Icons.person_outline, '/aboutMe', <String>[
      'about',
      'whoami',
      'skills',
    ]),
    page(l10n.documents, Icons.description_outlined, '/documents', <String>[
      'cv',
      'lebenslauf',
      'thesis',
      'pdf',
    ]),
    page(
      shared.blockEntryOverview,
      Icons.article_outlined,
      '/blockEntries',
      <String>['blog'],
    ),
    ...blogCommands(context, router, blogEntries),
    page(
      l10n.projectsTitle,
      Icons.rocket_launch_outlined,
      '/projects',
      <String>['projekte', 'projets', 'demo', 'omniaccelerant'],
    ),
    page(
      l10n.underTheHood,
      Icons.engineering_outlined,
      '/underTheHood',
      <String>['stats', 'zahlen', 'ci'],
    ),
    page(l10n.neuronsTitle, Icons.draw_outlined, '/neurons', <String>[
      'mnist',
      'neural',
      'ki',
      'ai',
      'digit',
      'ziffer',
    ]),
    page(l10n.colonyTitle, Icons.bug_report_outlined, '/colony', <String>[
      'ameisen',
      'ants',
      'fourmis',
      'simulation',
    ]),
    // Each document opens straight from the palette, as its Open button would.
    for (final File doc in siteDocuments(l10n))
      PaletteCommand(
        title: doc.label ?? doc.title,
        icon: Icons.picture_as_pdf_outlined,
        detail: doc.additionalInfo.split('\n').last,
        keywords: <String>[doc.title, 'pdf'],
        run: () => performFileAction(
          context,
          () => FileActionsScope.of(context).open(doc.baseDir + doc.title),
        ),
      ),
    page(l10n.data, Icons.folder_open_outlined, '/data'),
    page(l10n.books, Icons.menu_book_outlined, '/books'),
    page(l10n.films, Icons.movie_outlined, '/films'),
    page(l10n.games, Icons.sports_esports_outlined, '/games'),
    page(l10n.quotations, Icons.format_quote_outlined, '/quotations'),
    ...footerCommands(context, router, defaultFooterPageConfigs()),
    if (switches != null) ...appearanceCommands(context, switches),
    for (final RepoStats repo in repositories)
      PaletteCommand(
        title: repo.name,
        icon: Icons.code,
        detail: l10n.paletteRepository,
        keywords: <String>[
          'github',
          'repo',
          ...repo.topLanguages(),
          repo.description,
        ],
        run: () {
          final Uri uri = Uri.parse(repo.url);
          BrowserHelper.launchInBrowser(
            ExternalLinkConfig(host: uri.host, path: uri.path),
          );
        },
      ),
    ...profileCommands(context, socialLinks),
  ];
}
