import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:anthology/Media/Files/file.dart';
import 'package:anthology/Media/Files/file_tile.dart';
import 'package:anthology/Pages/Footer/footer.dart';
import 'package:anthology/Url/browser_helper.dart';
import 'package:anthology/Url/external_link_config.dart';
import 'package:anthology/app_attributes.dart';
import 'package:anthology/blog_dependent_app_attributes.dart';
import 'package:anthology/blog_page_config.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:jotrockenmitlocken/CommandPalette/command_palette.dart';
import 'package:jotrockenmitlocken/Pages/HomePage/search_trail.dart';
import 'package:jotrockenmitlocken/Pages/HomePage/sky_compass.dart';
import 'package:jotrockenmitlocken/l10n/app_localizations.dart';

/// The start page: who this is, the sky a desert ant navigates by, then the blog's entries.
class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.appAttributes,
    required this.blogDependentAppAttributes,
    required this.footer,
  });

  final AppAttributes appAttributes;
  final BlogDependentAppAttributes blogDependentAppAttributes;
  final Footer footer;

  @override
  Widget build(BuildContext context) {
    final List<BlogPageConfig> entries = blogDependentAppAttributes
        .blogDependentScreenConfigurations
        .getBlogPagesConfig();
    return ListView(
      children: <Widget>[
        _Hero(appAttributes: appAttributes),
        _Entries(entries: entries, appAttributes: appAttributes),
        // A medium or large layout shows the footer beside the page, as ANThology's pages do.
        if (!appAttributes.appSettings.disableFooter &&
            !appAttributes.showMediumSizeLayout &&
            !appAttributes.showLargeSizeLayout)
          footer,
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.appAttributes});

  final AppAttributes appAttributes;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool wide = constraints.maxWidth >= 840;
          final double pad = wide ? 56 : 24;
          final Widget sky = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: const SkyCompass(),
              ),
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Text(
                  l10n.homeSkyCaption,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          );
          final Widget text = _HeroText(appAttributes: appAttributes);
          return Stack(
            children: <Widget>[
              const Positioned.fill(child: SearchTrail()),
              Padding(
                padding: EdgeInsets.fromLTRB(pad, wide ? 72 : 40, pad, 56),
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          Expanded(flex: 6, child: text),
                          const SizedBox(width: 48),
                          Expanded(flex: 5, child: sky),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          text,
                          const SizedBox(height: 40),
                          sky,
                        ],
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HeroText extends StatelessWidget {
  const _HeroText({required this.appAttributes});

  final AppAttributes appAttributes;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool german = Localizations.localeOf(context).languageCode == 'de';
    final String title = german
        ? appAttributes.appSettings.appTitleDe
        : appAttributes.appSettings.appTitleEn;
    final double width = MediaQuery.sizeOf(context).width;
    final double nameSize = (width / 7).clamp(52, 120);
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String name =
        '${appAttributes.userSettings.firstName}\n${appAttributes.userSettings.lastName}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            name,
            style: text.displayLarge?.copyWith(
              fontSize: nameSize,
              fontWeight: FontWeight.w800,
              color: scheme.onSurface,
              height: 0.95,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(title, style: text.headlineSmall?.copyWith(color: scheme.primary)),
        TextButton.icon(
          style: TextButton.styleFrom(padding: EdgeInsets.zero),
          onPressed: () => context.go('/neurons'),
          icon: const Icon(Icons.draw_outlined),
          label: Text(l10n.neuronsTry),
        ),
        TextButton.icon(
          style: TextButton.styleFrom(padding: EdgeInsets.zero),
          onPressed: () => context.go('/colony'),
          icon: const Icon(Icons.bug_report_outlined),
          label: Text(l10n.colonyTry),
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Text(
            l10n.homeIntro,
            style: text.bodyLarge?.copyWith(
              color: scheme.onSurface,
              height: 1.55,
            ),
          ),
        ),
        const SizedBox(height: 32),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            FilledButton(
              onPressed: () => context.go('/blockEntries'),
              child: Text(l10n.homeReadBlog),
            ),
            OutlinedButton(
              onPressed: () => context.go('/documents'),
              child: Text(l10n.homeDocuments),
            ),
            TextButton.icon(
              onPressed: () => CommandPalette.open(context),
              icon: const Icon(Icons.search),
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Flexible(child: Text(l10n.homePalette)),
                  // A phone has no Ctrl key, and the cap would push the label past its width.
                  if (width >= 600) ...<Widget>[
                    const SizedBox(width: 10),
                    const _KeyCap('Ctrl K'),
                  ],
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Entries extends StatelessWidget {
  const _Entries({required this.entries, required this.appAttributes});

  final List<BlogPageConfig> entries;
  final AppAttributes appAttributes;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ExternalLinkConfig? gitHub =
        appAttributes.userSettings.socialMediaLinksConfig?['GitHub'];
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool wide = constraints.maxWidth >= 840;
        final double pad = wide ? 56 : 24;
        return Padding(
          padding: EdgeInsets.fromLTRB(pad, 56, pad, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Semantics(
                header: true,
                child: Text(
                  l10n.homeEntriesHeading,
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
              ),
              const SizedBox(height: 24),
              for (final BlogPageConfig entry in entries) ...<Widget>[
                const Divider(height: 1),
                _EntryRow(
                  entry: entry,
                  wide: wide,
                  repo: gitHub == null
                      ? null
                      : ExternalLinkConfig(
                          host: gitHub.host,
                          path: gitHub.path + entry.githubRepo,
                        ),
                ),
              ],
              const Divider(height: 1),
            ],
          ),
        );
      },
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({required this.entry, required this.wide, this.repo});

  final BlogPageConfig entry;
  final bool wide;
  final ExternalLinkConfig? repo;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final AnthologyLocalizations shared = AnthologyLocalizations.of(context)!;
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String label = Localizations.localeOf(context).languageCode == 'de'
        ? entry.shortDescriptionDE
        : entry.shortDescriptionEN;
    final Widget image = ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: Image.asset(
          entry.landingPageEntryImagePath,
          fit: BoxFit.cover,
          semanticLabel: entry.landingPageEntryImageCaptioning,
        ),
      ),
    );
    final Widget details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        InkWell(
          onTap: () => context.go(entry.getRoutingName()),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(label, style: text.headlineMedium),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${shared.lastModified} ${entry.lastModified}',
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            TextButton(
              onPressed: () => context.go(entry.getRoutingName()),
              child: Text(shared.visitBlogEntry),
            ),
            if (repo != null)
              TextButton.icon(
                onPressed: () => BrowserHelper.launchInBrowser(repo!),
                icon: const FaIcon(FontAwesomeIcons.github, size: 18),
                label: Text(l10n.homeSourceCode),
              ),
          ],
        ),
        // Its own row, at most 320 wide: in the Wrap a fixed width overflowed a phone at double text size.
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: FileTile(
            currentDocument: File(
              title: entry.fileTitle,
              additionalInfo: entry.fileAdditionalInfo,
              baseDir: entry.fileBaseDir,
            ),
          ),
        ),
        if (entry.landingPageEntryImageCaptioning != null) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            entry.landingPageEntryImageCaptioning!,
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox(width: 300, child: image),
                const SizedBox(width: 36),
                Expanded(child: details),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[image, const SizedBox(height: 16), details],
            ),
    );
  }
}

/// A keyboard shortcut drawn as a key.
class _KeyCap extends StatelessWidget {
  const _KeyCap(this.keys);

  final String keys;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outline),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        keys,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
