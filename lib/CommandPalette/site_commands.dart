import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:anthology/Media/Files/file.dart';
import 'package:anthology/Media/Files/file_actions.dart';
import 'package:anthology/Url/browser_helper.dart';
import 'package:anthology/Url/external_link_config.dart';
import 'package:anthology/blog_page_config.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:anthology/Widgets/CommandPalette/command_palette.dart';
import 'package:jotrockenmitlocken/Pages/DocumentsPage/documents_page.dart';
import 'package:jotrockenmitlocken/Pages/UnderTheHood/engineering_stats.dart';
import 'package:jotrockenmitlocken/l10n/app_localizations.dart';

/// The shell's theme and language switches, so the palette works them too; [languages] are language codes in the
/// shell's order, the index [setLanguage] takes.
typedef PaletteSwitches = ({
  bool useLightMode,
  void Function(bool useLightMode) setLightMode,
  List<String> languages,
  void Function(int index) setLanguage,
});

/// Each language under its own name, as a reader looking for it would write it.
const Map<String, String> _languageNames = <String, String>{
  'de': 'Deutsch',
  'en': 'English',
  'fr': 'Français',
};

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
  final bool german = Localizations.localeOf(context).languageCode == 'de';
  PaletteCommand page(
    String title,
    IconData icon,
    String route, [
    List<String> keywords = const <String>[],
  ]) => PaletteCommand(
    title: title,
    icon: icon,
    detail: route,
    keywords: keywords,
    run: () => router.go(route),
  );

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
    for (final BlogPageConfig entry in blogEntries)
      page(
        german ? entry.shortDescriptionDE : entry.shortDescriptionEN,
        Icons.science_outlined,
        entry.getRoutingName(),
        <String>['blog', entry.githubRepo],
      ),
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
    page(shared.imprint, Icons.gavel_outlined, '/imprint', <String>[
      'impressum',
    ]),
    page(shared.contact, Icons.mail_outline, '/contact', <String>['mail']),
    page(shared.privacyPolicy, Icons.shield_outlined, '/privacyPolicy'),
    page(
      shared.openSourceLicenses,
      Icons.balance_outlined,
      '/openSourceLicenses',
      <String>['licenses', 'lizenzen'],
    ),
    if (switches != null) ...<PaletteCommand>[
      PaletteCommand(
        title: switches.useLightMode
            ? l10n.paletteDarkMode
            : l10n.paletteLightMode,
        icon: switches.useLightMode
            ? Icons.dark_mode_outlined
            : Icons.light_mode_outlined,
        keywords: const <String>[
          'theme',
          'design',
          'dark',
          'light',
          'dunkel',
          'hell',
          'sombre',
          'clair',
        ],
        run: () => switches.setLightMode(!switches.useLightMode),
      ),
      for (final (int index, String code) in switches.languages.indexed)
        if (code != Localizations.localeOf(context).languageCode)
          PaletteCommand(
            title: _languageNames[code] ?? code.toUpperCase(),
            icon: Icons.translate,
            detail: l10n.paletteLanguage,
            keywords: <String>[code, 'language', 'sprache', 'langue'],
            run: () => switches.setLanguage(index),
          ),
    ],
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
    for (final MapEntry<String, ExternalLinkConfig> link in socialLinks.entries)
      PaletteCommand(
        title: l10n.paletteOpenProfile(link.key),
        icon: Icons.open_in_new,
        detail:
            link.value.host +
            (link.value.path.startsWith('/') ? '' : '/') +
            link.value.path,
        keywords: <String>[link.key, 'link'],
        run: () => BrowserHelper.launchInBrowser(link.value),
      ),
  ];
}
