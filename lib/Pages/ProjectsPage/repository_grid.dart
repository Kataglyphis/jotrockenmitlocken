import 'package:anthology/Media/copy_text_button.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import 'package:anthology/Decoration/hover_card.dart';
import 'package:jotrockenmitlocken/Pages/ProjectsPage/language_colors.dart';
import 'package:jotrockenmitlocken/Pages/ProjectsPage/projects_page.dart';
import 'package:jotrockenmitlocken/Pages/UnderTheHood/check_status.dart';
import 'package:jotrockenmitlocken/Pages/UnderTheHood/engineering_stats.dart';
import 'package:jotrockenmitlocken/l10n/app_localizations.dart';

/// Every other repository as a card that opens it, narrowed down by its main language.
class RepositoryGrid extends StatefulWidget {
  const RepositoryGrid({super.key, required this.repositories});

  final List<RepoStats> repositories;

  /// A repository's largest language, or null when GitHub counts no code.
  /// The command that clones [repo] with its submodules.
  static String cloneCommand(RepoStats repo) =>
      'git clone --recurse-submodules ${repo.url}.git';

  static String? mainLanguage(RepoStats repo) =>
      repo.topLanguages(1).firstOrNull;

  /// The main languages, the most common first, then by name.
  static List<String> languagesOf(List<RepoStats> repositories) {
    final Map<String, int> count = <String, int>{};
    for (final RepoStats r in repositories) {
      final String? language = mainLanguage(r);
      if (language != null) count[language] = (count[language] ?? 0) + 1;
    }
    return count.keys.toList()..sort((String a, String b) {
      final int byCount = count[b]!.compareTo(count[a]!);
      return byCount != 0 ? byCount : a.compareTo(b);
    });
  }

  /// Whether every word of [query] appears, in any case, in [repo]'s name, description or languages.
  static bool matches(RepoStats repo, String query) {
    final String haystack = <String>[
      repo.name,
      repo.description,
      ...repo.languages.keys,
    ].join(' ').toLowerCase();
    return query
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((String word) => word.isNotEmpty)
        .every(haystack.contains);
  }

  @override
  State<RepositoryGrid> createState() => _RepositoryGridState();
}

class _RepositoryGridState extends State<RepositoryGrid> {
  String? _language;
  final TextEditingController _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final List<String> languages = RepositoryGrid.languagesOf(
      widget.repositories,
    );
    final List<RepoStats> shown = <RepoStats>[
      for (final RepoStats r in widget.repositories)
        if ((_language == null ||
                RepositoryGrid.mainLanguage(r) == _language) &&
            RepositoryGrid.matches(r, _query.text))
          r,
    ];
    final bool still = MediaQuery.disableAnimationsOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: TextField(
            controller: _query,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l10n.projectsSearch,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: l10n.projectsSearchClear,
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(_query.clear),
                    ),
              border: const OutlineInputBorder(),
              isDense: true,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Semantics(
          container: true,
          label: l10n.projectsFilterLabel,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              ChoiceChip(
                label: Text(l10n.projectsFilterAll),
                selected: _language == null,
                onSelected: (_) => setState(() => _language = null),
              ),
              for (final String language in languages)
                ChoiceChip(
                  avatar: _Dot(language),
                  label: Text(language),
                  selected: _language == language,
                  onSelected: (bool on) =>
                      setState(() => _language = on ? language : null),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Semantics(
          liveRegion: true,
          child: Text(
            l10n.projectsMoreCount(shown.length),
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
        const SizedBox(height: 20),
        AnimatedSize(
          duration: still ? Duration.zero : const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: still ? Duration.zero : const Duration(milliseconds: 220),
            layoutBuilder: (Widget? current, List<Widget> previous) => Stack(
              alignment: Alignment.topCenter,
              children: <Widget>[...previous, ?current],
            ),
            child: _Cards(key: ValueKey<String?>(_language), repos: shown),
          ),
        ),
      ],
    );
  }
}

/// The cards in rows of one, two or three by the width; the cards in a row share its height.
class _Cards extends StatelessWidget {
  const _Cards({super.key, required this.repos});

  final List<RepoStats> repos;

  static const double _gap = 16;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final double width = constraints.maxWidth;
      final int columns = width >= 900
          ? 3
          : width >= 560
          ? 2
          : 1;
      return Column(
        children: <Widget>[
          for (int start = 0; start < repos.length; start += columns)
            Padding(
              padding: EdgeInsets.only(top: start == 0 ? 0 : _gap),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    for (int i = start; i < start + columns; i++) ...<Widget>[
                      if (i > start) const SizedBox(width: _gap),
                      Expanded(
                        child: i < repos.length
                            ? _RepoCard(repo: repos[i])
                            : const SizedBox(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );
}

class _RepoCard extends StatelessWidget {
  const _RepoCard({required this.repo});

  final RepoStats repo;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String? language = RepositoryGrid.mainLanguage(repo);
    return HoverCard(
      padding: const EdgeInsets.all(20),
      onTap: () => openUrl(repo.url),
      child: Semantics(
        link: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    repo.name,
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                // Its own target inside the card, like the docs button: most of these repositories bring submodules.
                CopyTextButton(
                  text: RepositoryGrid.cloneCommand(repo),
                  tooltip: AppLocalizations.of(context)!.projectsCopyClone,
                  copiedTooltip: AnthologyLocalizations.of(context)!.copied,
                ),
                // Font Awesome's solid style: used once, its 405 KB font ships as these few glyphs instead of whole.
                FaIcon(
                  FontAwesomeIcons.arrowUpRightFromSquare,
                  size: 14,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
            if (repo.description.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                repo.description.trim(),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
            const Spacer(),
            const SizedBox(height: 16),
            if (repo.languages.isNotEmpty) ...<Widget>[
              LanguageBar(repo.languages),
              const SizedBox(height: 12),
            ],
            Wrap(
              spacing: 16,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                if (language != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      _Dot(language),
                      const SizedBox(width: 6),
                      Text(language, style: text.bodySmall),
                    ],
                  ),
                CheckStatus(repo: repo),
                if (repo.homepage.isNotEmpty)
                  // Its own target inside the card: the card opens the code, this the docs site.
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    onPressed: () => openUrl(repo.homepage),
                    icon: const Icon(Icons.menu_book_outlined, size: 18),
                    label: Text(AppLocalizations.of(context)!.projectsDocs),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot(this.language);

  final String language;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: languageColor(language, Theme.of(context).colorScheme),
        shape: BoxShape.circle,
      ),
    ),
  );
}
