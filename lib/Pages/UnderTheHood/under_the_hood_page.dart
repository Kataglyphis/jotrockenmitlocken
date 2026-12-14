import 'dart:convert';
import 'dart:ui' show FontFeature;

import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:anthology/Pages/Footer/footer.dart';
import 'package:anthology/Url/browser_helper.dart';
import 'package:anthology/Url/external_link_config.dart';
import 'package:anthology/app_attributes.dart';
import 'package:jotrockenmitlocken/Pages/UnderTheHood/engineering_stats.dart';
import 'package:jotrockenmitlocken/l10n/app_localizations.dart';

/// The bundled numbers; `scripts/collect_engineering_stats.py` refreshes them on every deploy.
const String engineeringStatsPath = 'assets/settings/engineering_stats.json';

Future<EngineeringStats> loadEngineeringStats([AssetBundle? bundle]) async {
  final String raw = await (bundle ?? rootBundle).loadString(
    engineeringStatsPath,
  );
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
    final AppAttributes a = widget.appAttributes;
    return FutureBuilder<EngineeringStats>(
      future: _stats,
      builder: (BuildContext context, AsyncSnapshot<EngineeringStats> snap) {
        final Widget body;
        if (snap.hasData) {
          body = _StatsBody(stats: snap.requireData);
        } else if (snap.hasError) {
          body = Text(l10n.hoodLoadError(snap.error.toString()));
        } else {
          body = const Center(child: CircularProgressIndicator());
        }
        return LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double pad = constraints.maxWidth >= 840 ? 56 : 24;
            return ListView(
              children: <Widget>[
                Padding(
                  padding: EdgeInsets.fromLTRB(pad, 48, pad, 48),
                  child: Align(
                    alignment: AlignmentDirectional.topStart,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1000),
                      child: body,
                    ),
                  ),
                ),
                if (!a.appSettings.disableFooter &&
                    !a.showMediumSizeLayout &&
                    !a.showLargeSizeLayout)
                  widget.footer,
              ],
            );
          },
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
        Semantics(
          header: true,
          child: Text(l10n.underTheHood, style: text.displayMedium),
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Text(
            l10n.hoodIntro,
            style: text.bodyLarge?.copyWith(height: 1.55),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.hoodAsOf(DateFormat.yMMMMd(locale).format(stats.generatedAt)),
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 40),
        _Ledger(
          rows: <(String, String)>[
            (n.format(stats.repositories.length), l10n.hoodRepos),
            (n.format(stats.mutations), l10n.hoodMutations),
            (n.format(stats.testSuites), l10n.hoodTestSuites),
            (
              '${n.format(stats.checksPassed)}/${n.format(stats.checksTotal)}',
              l10n.hoodChecks,
            ),
          ],
        ),
        const SizedBox(height: 56),
        Semantics(
          header: true,
          child: Text(l10n.hoodLanguages, style: text.headlineLarge),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.hoodLanguagesNote,
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        _LanguageBars(
          shares: stats.languageShares(other: l10n.hoodOther),
          format: NumberFormat.decimalPercentPattern(
            locale: locale,
            decimalDigits: 1,
          ),
        ),
        const SizedBox(height: 56),
        Semantics(
          header: true,
          child: Text(l10n.hoodRepositories, style: text.headlineLarge),
        ),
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

/// Each row a number set large beside the sentence that says what it counts.
class _Ledger extends StatelessWidget {
  const _Ledger({required this.rows});

  final List<(String, String)> rows;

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
          children: <Widget>[
            for (final (String value, String label) in rows)
              Padding(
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
              ),
          ],
        );
      },
    );
  }
}

/// One series, ranked: a single-hue bar per language with its share written beside it.
class _LanguageBars extends StatelessWidget {
  const _LanguageBars({required this.shares, required this.format});

  final List<LanguageShare> shares;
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
                '(${NumberFormat.compact().format(s.bytes)} B)',
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: <Widget>[
                  SizedBox(
                    width: 110,
                    child: Text(s.language, style: text.bodyLarge),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (BuildContext context, BoxConstraints c) =>
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Container(
                              height: 14,
                              width: c.maxWidth * s.share / maxShare,
                              decoration: BoxDecoration(
                                color: scheme.primary,
                                borderRadius:
                                    const BorderRadiusDirectional.horizontal(
                                      end: Radius.circular(4),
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
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool dark = scheme.brightness == Brightness.dark;
    final int total = repo.checksPassed + repo.checksFailed;
    final bool green = total > 0 && repo.checksFailed == 0;
    final Color statusColor = total == 0
        ? scheme.onSurfaceVariant
        : green
        ? (dark ? const Color(0xFF7FD69A) : const Color(0xFF1B6B36))
        : scheme.error;
    final Uri uri = Uri.parse(repo.url);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          InkWell(
            onTap: () => BrowserHelper.launchInBrowser(
              ExternalLinkConfig(host: uri.host, path: uri.path),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(repo.name, style: text.headlineSmall),
            ),
          ),
          if (repo.description.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(repo.description, style: text.bodyLarge),
            ),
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
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    total == 0
                        ? Icons.remove_circle_outline
                        : green
                        ? Icons.check_circle_outline
                        : Icons.error_outline,
                    size: 18,
                    color: statusColor,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    total == 0
                        ? l10n.hoodNoChecks
                        : l10n.hoodChecksLine(repo.checksPassed, total),
                    style: text.bodyMedium,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
