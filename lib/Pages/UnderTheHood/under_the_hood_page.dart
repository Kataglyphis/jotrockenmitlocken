import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:anthology/Pages/Footer/footer.dart';
import 'package:anthology/Pages/content_page.dart';
import 'package:anthology/Url/browser_helper.dart';
import 'package:anthology/Url/external_link_config.dart';
import 'package:anthology/app_attributes.dart';
import 'package:jotrockenmitlocken/Pages/ProjectsPage/language_colors.dart';
import 'package:jotrockenmitlocken/Pages/UnderTheHood/check_status.dart';
import 'package:jotrockenmitlocken/Pages/UnderTheHood/engineering_stats.dart';
import 'package:anthology/Widgets/Motion/grow_in.dart';
import 'package:anthology/Decoration/section_heading.dart';
import 'package:jotrockenmitlocken/l10n/app_localizations.dart';

/// The bundled numbers; `scripts/collect_engineering_stats.py` refreshes them on every deploy.
const String engineeringStatsPath = 'assets/settings/engineering_stats.json';

Future<EngineeringStats> loadEngineeringStats([AssetBundle? bundle]) {
  if (bundle != null) return _readEngineeringStats(bundle);
  // Read and parsed once for the whole app: the projects page, this page and the palette share it.
  return _engineeringStats ??= _readEngineeringStats(rootBundle).then(
    (EngineeringStats stats) => _loadedEngineeringStats = stats,
    onError: (Object error, StackTrace stack) {
      _engineeringStats = null; // A later visit tries again.
      Error.throwWithStackTrace(error, stack);
    },
  );
}

Future<EngineeringStats>? _engineeringStats;
EngineeringStats? _loadedEngineeringStats;

/// The numbers once [loadEngineeringStats] has read them, else null; for code that cannot wait.
EngineeringStats? get loadedEngineeringStats => _loadedEngineeringStats;

Future<EngineeringStats> _readEngineeringStats(AssetBundle bundle) async {
  final String raw = await bundle.loadString(engineeringStatsPath);
  return EngineeringStats.fromJson(jsonDecode(raw) as Map<String, dynamic>);
}

/// Real numbers about the work behind the site: repositories, tests, mutations, CI and languages.
class UnderTheHoodPage extends StatefulWidget {
  const UnderTheHoodPage({
    super.key,
    required this.appAttributes,
    required this.footer,
  });

  final AppAttributes appAttributes;
  final Footer footer;

  @override
  State<UnderTheHoodPage> createState() => _UnderTheHoodPageState();
}

class _UnderTheHoodPageState extends State<UnderTheHoodPage> {
  late final Future<EngineeringStats> _stats = loadEngineeringStats();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final String locale = Localizations.localeOf(context).toString();
    return FutureBuilder<EngineeringStats>(
      future: _stats,
      // Usually read already (the palette starts it): then the page opens with its data, not a spinner.
      initialData: loadedEngineeringStats,
      builder: (BuildContext context, AsyncSnapshot<EngineeringStats> snap) {
        final Widget body;
        if (snap.hasData) {
          body = _StatsBody(stats: snap.requireData);
        } else if (snap.hasError) {
          body = Text(l10n.hoodLoadError(snap.error.toString()));
        } else {
          body = const Center(child: CircularProgressIndicator());
        }
        return ContentPage(
          appAttributes: widget.appAttributes,
          footer: widget.footer,
          title: l10n.underTheHood,
          intro: l10n.hoodIntro,
          note: snap.hasData
              ? l10n.hoodAsOf(
                  DateFormat.yMMMMd(
                    locale,
                  ).format(snap.requireData.generatedAt),
                )
              : null,
          maxWidth: 1000,
          builder: (BuildContext context, bool _) => body,
        );
      },
    );
  }
}

class _StatsBody extends StatelessWidget {
  const _StatsBody({required this.stats});

  final EngineeringStats stats;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final String locale = Localizations.localeOf(context).toString();
    final NumberFormat n = NumberFormat.decimalPattern(locale);
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _Ledger(
          rows: <(int, String Function(int), String)>[
            (stats.repositories.length, n.format, l10n.hoodRepos),
            (stats.mutations, n.format, l10n.hoodMutations),
            (stats.testSuites, n.format, l10n.hoodTestSuites),
            (
              stats.checksPassed,
              (int passed) =>
                  '${n.format(passed)}/${n.format(stats.checksTotal)}',
              l10n.hoodChecks,
            ),
          ],
        ),
        const SizedBox(height: 56),
        SectionHeading(l10n.hoodLanguages),
        const SizedBox(height: 8),
        Text(
          l10n.hoodLanguagesNote,
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        _LanguageBars(
          shares: stats.languageShares(other: l10n.hoodOther),
          other: l10n.hoodOther,
          format: NumberFormat.decimalPercentPattern(
            locale: locale,
            decimalDigits: 1,
          ),
        ),
        const SizedBox(height: 56),
        SectionHeading(l10n.hoodRepositories),
        const SizedBox(height: 16),
        for (final RepoStats repo in stats.repositories) ...<Widget>[
          const Divider(height: 1),
          _RepoRow(repo: repo),
        ],
        const Divider(height: 1),
      ],
    );
  }
}

/// Each row a number set large beside the sentence that says what it counts; the numbers count up once.
class _Ledger extends StatelessWidget {
  const _Ledger({required this.rows});

  final List<(int, String Function(int), String)> rows;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextStyle number =
        (Theme.of(context).textTheme.displayMedium ?? const TextStyle())
            .copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.primary,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            );
    final TextStyle? sentence = Theme.of(
      context,
    ).textTheme.titleMedium?.copyWith(height: 1.4);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool wide = constraints.maxWidth >= 640;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            for (final (int target, String Function(int) format, String label)
                in rows)
              GrowIn(
                builder: (BuildContext context, double t) {
                  final String value = format((target * t).round());
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: wide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: <Widget>[
                              SizedBox(
                                width: 260,
                                child: Text(
                                  value,
                                  style: number,
                                  textAlign: TextAlign.end,
                                ),
                              ),
                              const SizedBox(width: 28),
                              Expanded(child: Text(label, style: sentence)),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(value, style: number),
                              Text(label, style: sentence),
                            ],
                          ),
                  );
                },
              ),
          ],
        );
      },
    );
  }
}

/// One series, ranked: a single-hue bar per language with its share written beside it.
class _LanguageBars extends StatelessWidget {
  const _LanguageBars({
    required this.shares,
    required this.format,
    required this.other,
  });

  final List<LanguageShare> shares;

  /// The label of the bar that sums the smaller languages; it stays grey.
  final String other;
  final NumberFormat format;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final double maxShare = shares.isEmpty ? 1 : shares.first.share;
    return Column(
      children: <Widget>[
        for (final LanguageShare s in shares)
          Tooltip(
            message:
                '${s.language}: ${format.format(s.share)} '
                '(${formatBytes(s.bytes, Localizations.localeOf(context).toString())})',
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: <Widget>[
                  SizedBox(
                    width: 110,
                    child: Text(s.language, style: text.bodyLarge),
                  ),
                  Expanded(
                    // A faint full-length track under each bar, so short shares still read against the whole.
                    child: LayoutBuilder(
                      builder: (BuildContext context, BoxConstraints c) =>
                          Container(
                            height: 12,
                            alignment: AlignmentDirectional.centerStart,
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: GrowIn(
                              builder: (BuildContext context, double t) =>
                                  Container(
                                    width: c.maxWidth * s.share / maxShare * t,
                                    decoration: BoxDecoration(
                                      color: s.language == other
                                          ? scheme.outline
                                          : languageColor(s.language, scheme),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                            ),
                          ),
                    ),
                  ),
                  SizedBox(
                    width: 64,
                    child: Text(
                      format.format(s.share),
                      textAlign: TextAlign.end,
                      style: text.bodyMedium?.copyWith(
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _RepoRow extends StatelessWidget {
  const _RepoRow({required this.repo});

  final RepoStats repo;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Uri uri = Uri.parse(repo.url);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Coloured and marked as a link: it opens the repository on GitHub.
          Semantics(
            link: true,
            child: InkWell(
              onTap: () => BrowserHelper.launchInBrowser(
                ExternalLinkConfig(host: uri.host, path: uri.path),
              ),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        repo.name,
                        style: text.headlineSmall?.copyWith(
                          color: scheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FaIcon(
                      FontAwesomeIcons.arrowUpRightFromSquare,
                      size: 14,
                      color: scheme.primary,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (repo.description.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(repo.description, style: text.bodyLarge),
            ),
          if (repo.languages.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            // As on the projects page's cards; the names stay written beside the checks.
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: LanguageBar(repo.languages),
            ),
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 20,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(
                repo.topLanguages().join(', '),
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              CheckStatus(repo: repo),
            ],
          ),
        ],
      ),
    );
  }
}
