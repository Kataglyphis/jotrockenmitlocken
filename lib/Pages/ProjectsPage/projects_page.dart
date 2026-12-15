import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import 'package:anthology/Pages/Footer/footer.dart';
import 'package:anthology/Url/browser_helper.dart';
import 'package:anthology/Url/external_link_config.dart';
import 'package:anthology/app_attributes.dart';
import 'package:jotrockenmitlocken/Pages/UnderTheHood/check_status.dart';
import 'package:jotrockenmitlocken/Pages/UnderTheHood/engineering_stats.dart';
import 'package:jotrockenmitlocken/Pages/UnderTheHood/under_the_hood_page.dart';
import 'package:jotrockenmitlocken/l10n/app_localizations.dart';

/// Opens a full `https://` URL through ANThology's browser helper.
void openUrl(String url) {
  final Uri uri = Uri.parse(url);
  BrowserHelper.launchInBrowser(
    ExternalLinkConfig(host: uri.host, path: uri.path),
  );
}

/// The featured projects from the Kataglyphis profile, the first one large with its live demo.
class ProjectsPage extends StatefulWidget {
  const ProjectsPage({
    super.key,
    required this.appAttributes,
    required this.footer,
  });

  final AppAttributes appAttributes;
  final Footer footer;

  @override
  State<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends State<ProjectsPage> {
  late final Future<EngineeringStats> _stats = loadEngineeringStats();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final AppAttributes a = widget.appAttributes;
    final TextTheme text = Theme.of(context).textTheme;
    return FutureBuilder<EngineeringStats>(
      future: _stats,
      builder: (BuildContext context, AsyncSnapshot<EngineeringStats> snap) {
        return LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool wide = constraints.maxWidth >= 900;
            final double pad = wide ? 56 : 24;
            final List<Widget> body;
            if (snap.hasData) {
              final List<(FeaturedProject, RepoStats)> showcase =
                  snap.requireData.showcase;
              body = <Widget>[
                for (int i = 0; i < showcase.length; i++) ...<Widget>[
                  const Divider(height: 1),
                  _ProjectRow(
                    project: showcase[i].$1,
                    repo: showcase[i].$2,
                    wide: wide,
                    lead: i == 0,
                  ),
                ],
                const Divider(height: 1),
              ];
            } else if (snap.hasError) {
              body = <Widget>[
                Text(l10n.projectsLoadError(snap.error.toString())),
              ];
            } else {
              body = <Widget>[const Center(child: CircularProgressIndicator())];
            }
            return ListView(
              children: <Widget>[
                Padding(
                  padding: EdgeInsets.fromLTRB(pad, 48, pad, 48),
                  child: Align(
                    alignment: AlignmentDirectional.topStart,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1100),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Semantics(
                            header: true,
                            child: Text(
                              l10n.projectsTitle,
                              style: text.displayMedium,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 640),
                            child: Text(
                              l10n.projectsIntro,
                              style: text.bodyLarge?.copyWith(height: 1.55),
                            ),
                          ),
                          const SizedBox(height: 32),
                          ...body,
                        ],
                      ),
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

class _ProjectRow extends StatelessWidget {
  const _ProjectRow({
    required this.project,
    required this.repo,
    required this.wide,
    required this.lead,
  });

  final FeaturedProject project;
  final RepoStats repo;
  final bool wide;

  /// The first project: a large image beside the text.
  final bool lead;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String? image = project.image;
    final Widget? picture = image == null
        ? null
        : ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: lead
                ? Image.asset(
                    image,
                    fit: BoxFit.cover,
                    semanticLabel: l10n.projectsScreenshot(repo.name),
                  )
                : ColoredBox(
                    color: scheme.surfaceContainerHigh,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Image.asset(
                        image,
                        width: 72,
                        height: 72,
                        fit: BoxFit.contain,
                        semanticLabel: l10n.projectsLogo(repo.name),
                      ),
                    ),
                  ),
          );
    final String? demo = project.demo;
    final Widget details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            repo.name,
            style: lead ? text.headlineLarge : text.headlineSmall,
          ),
        ),
        if (repo.description.isNotEmpty) ...<Widget>[
          const SizedBox(height: 8),
          Text(repo.description, style: text.bodyLarge),
        ],
        const SizedBox(height: 12),
        Wrap(
          spacing: 20,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Text(
              repo.topLanguages().join(', '),
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            CheckStatus(repo: repo),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            if (demo != null)
              FilledButton.icon(
                onPressed: () => openUrl(demo),
                icon: const Icon(Icons.play_arrow),
                label: Text(l10n.projectsTryLive),
              ),
            if (repo.homepage.isNotEmpty)
              OutlinedButton.icon(
                onPressed: () => openUrl(repo.homepage),
                icon: const Icon(Icons.menu_book_outlined),
                label: Text(l10n.projectsDocs),
              ),
            TextButton.icon(
              onPressed: () => openUrl(repo.url),
              icon: const FaIcon(FontAwesomeIcons.github, size: 18),
              label: Text(l10n.projectsSource),
            ),
          ],
        ),
        if (demo != null) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            l10n.projectsLiveNote,
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ],
    );
    final Widget layout;
    if (picture == null) {
      layout = details;
    } else if (lead && wide) {
      layout = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(flex: 6, child: picture),
          const SizedBox(width: 40),
          Expanded(flex: 5, child: details),
        ],
      );
    } else if (lead) {
      layout = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[picture, const SizedBox(height: 20), details],
      );
    } else {
      layout = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          picture,
          const SizedBox(width: 24),
          Expanded(child: details),
        ],
      );
    }
    return Padding(
      padding: EdgeInsets.symmetric(vertical: lead ? 32 : 24),
      child: layout,
    );
  }
}
