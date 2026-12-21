import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import 'package:anthology/Pages/Footer/footer.dart';
import 'package:anthology/Media/Image/sized_asset_image.dart';
import 'package:anthology/Pages/content_page.dart';
import 'package:anthology/Url/browser_helper.dart';
import 'package:anthology/Url/external_link_config.dart';
import 'package:anthology/app_attributes.dart';
import 'package:jotrockenmitlocken/Pages/UnderTheHood/check_status.dart';
import 'package:jotrockenmitlocken/Pages/UnderTheHood/engineering_stats.dart';
import 'package:jotrockenmitlocken/Pages/UnderTheHood/under_the_hood_page.dart';
import 'package:anthology/Decoration/section_heading.dart';
import 'package:anthology/Widgets/Motion/hover_zoom.dart';
import 'package:jotrockenmitlocken/Pages/ProjectsPage/repository_grid.dart';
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
    return FutureBuilder<EngineeringStats>(
      future: _stats,
      // Usually read already (the palette starts it): then the page opens with its data, not a spinner.
      initialData: loadedEngineeringStats,
      builder: (BuildContext context, AsyncSnapshot<EngineeringStats> snap) {
        return ContentPage(
          appAttributes: widget.appAttributes,
          footer: widget.footer,
          title: l10n.projectsTitle,
          intro: l10n.projectsIntro,
          builder: (BuildContext context, bool wide) {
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
                  ),
                ],
                const Divider(height: 1),
                if (snap.requireData.more.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 64),
                  SectionHeading(l10n.projectsMoreHeading),
                  const SizedBox(height: 12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Text(
                      l10n.projectsMoreIntro,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                  const SizedBox(height: 24),
                  RepositoryGrid(repositories: snap.requireData.more),
                ],
              ];
            } else if (snap.hasError) {
              body = <Widget>[
                Text(l10n.projectsLoadError(snap.error.toString())),
              ];
            } else {
              body = <Widget>[const Center(child: CircularProgressIndicator())];
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: body,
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
  });

  final FeaturedProject project;
  final RepoStats repo;
  final bool wide;

  /// A project with a live demo shows a large screenshot of it beside the text, the others their logo.
  bool get lead => project.demo != null;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String? image = project.image;
    final Widget? picture = image == null
        ? null
        : ClipRRect(
            borderRadius: BorderRadius.circular(lead ? 16 : 14),
            child: lead
                ? HoverZoom(
                    scale: 1.03,
                    child: SizedAssetImage(
                      image,
                      fit: BoxFit.cover,
                      semanticLabel: l10n.projectsScreenshot(repo.name),
                    ),
                  )
                : ColoredBox(
                    color: scheme.surfaceContainerHigh,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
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
    } else if (lead || !wide) {
      // On a phone the text gets the whole width; beside a logo it would wrap every few words.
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
