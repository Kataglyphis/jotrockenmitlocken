import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:anthology/Widgets/Scroll/on_screen_tickers.dart';
import 'package:anthology/Media/Files/file.dart';
import 'package:anthology/Media/Files/file_tile.dart';
import 'package:anthology/Media/Image/sized_asset_image.dart';
import 'package:anthology/Pages/Footer/footer.dart';
import 'package:anthology/Url/browser_helper.dart';
import 'package:anthology/Url/external_link_config.dart';
import 'package:anthology/app_attributes.dart';
import 'package:anthology/blog_dependent_app_attributes.dart';
import 'package:anthology/blog_page_config.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:anthology/Widgets/CommandPalette/command_palette.dart';
import 'package:anthology/Widgets/Motion/reveal.dart';
import 'package:jotrockenmitlocken/Pages/HomePage/search_trail.dart';
import 'package:jotrockenmitlocken/Pages/HomePage/sky_compass.dart';
import 'package:anthology/Decoration/hover_card.dart';
import 'package:anthology/Widgets/Motion/hover_zoom.dart';
import 'package:anthology/Decoration/section_heading.dart';
import 'package:jotrockenmitlocken/Pages/HomePage/reading_time.dart';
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
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      // Two faint glows of the theme's own colours over the low container, fading into the page below.
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[scheme.surfaceContainerLow, scheme.surface],
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0.75, -0.35),
            radius: 1.1,
            colors: <Color>[
              scheme.primaryContainer.withValues(alpha: 0.28),
              scheme.primaryContainer.withValues(alpha: 0),
            ],
          ),
        ),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool wide = constraints.maxWidth >= 840;
            final double pad = wide ? 56 : 24;
            // A tablet stacks the sky under the text; centred, it no longer leaves a void to its right.
            final bool centreSky = !wide && constraints.maxWidth >= 600;
            final Widget sky = Column(
              crossAxisAlignment: centreSky
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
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
            final Widget revealedSky = Reveal(
              delay: const Duration(milliseconds: 180),
              child: sky,
            );
            return Stack(
              children: <Widget>[
                // The trail animates for seconds; on its own layer the text and the sky are not repainted with it.
                const Positioned.fill(
                  child: RepaintBoundary(child: SearchTrail()),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(pad, wide ? 72 : 40, pad, 56),
                  child: wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: <Widget>[
                            Expanded(flex: 6, child: text),
                            const SizedBox(width: 48),
                            Expanded(flex: 5, child: revealedSky),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            text,
                            const SizedBox(height: 40),
                            revealedSky,
                          ],
                        ),
                ),
              ],
            );
          },
        ),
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
    final double nameSize = (width / 8).clamp(48, 120);
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String name =
        '${appAttributes.userSettings.firstName}\n${appAttributes.userSettings.lastName}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Reveal(
          child: Semantics(
            header: true,
            // The name runs from the text colour into the theme's primary, top left to bottom right.
            child: ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (Rect bounds) => LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  scheme.onSurface,
                  Color.lerp(scheme.onSurface, scheme.primary, 0.75)!,
                ],
              ).createShader(bounds),
              child: Text(
                name,
                style: text.displayLarge?.copyWith(
                  fontSize: nameSize,
                  fontWeight: FontWeight.w800,
                  color: scheme.onSurface,
                  height: 0.95,
                  letterSpacing: -nameSize * 0.03,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Reveal(
          delay: const Duration(milliseconds: 90),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: text.headlineSmall?.copyWith(color: scheme.primary),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                onPressed: () => context.go('/neurons'),
                icon: const Icon(Icons.draw_outlined),
                label: Text(l10n.neuronsTry),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                onPressed: () => context.go('/colony'),
                icon: const Icon(Icons.bug_report_outlined),
                label: Text(l10n.colonyTry),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Reveal(
          delay: const Duration(milliseconds: 160),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Text(
              l10n.homeIntro,
              style: text.bodyLarge?.copyWith(
                color: scheme.onSurface,
                height: 1.6,
              ),
            ),
          ),
        ),
        const SizedBox(height: 32),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            FilledButton.icon(
              onPressed: () => context.go('/blockEntries'),
              icon: const Icon(Icons.arrow_forward, size: 18),
              iconAlignment: IconAlignment.end,
              label: Text(l10n.homeReadBlog),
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
                    // The palette answers both; a Mac's keyboard says ⌘.
                    _KeyCap(switch (Theme.of(context).platform) {
                      TargetPlatform.macOS || TargetPlatform.iOS => '⌘ K',
                      _ => 'Ctrl K',
                    }),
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
          // As wide as ContentPage lets the other pages grow, so the rows do not stretch across a large screen.
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SectionHeading(l10n.homeEntriesHeading),
                  const SizedBox(height: 28),
                  for (final BlogPageConfig entry in entries) ...<Widget>[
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
                    const SizedBox(height: 20),
                  ],
                ],
              ),
            ),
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
      borderRadius: BorderRadius.circular(14),
      child: AspectRatio(
        aspectRatio: 16 / 10,
        // An animated entry just below a laptop's screen kept the page drawing 13 frames a second.
        child: OnScreenTickers(
          child: HoverZoom(
            child: SizedAssetImage(
              entry.landingPageEntryImagePath,
              fit: BoxFit.cover,
              semanticLabel: entry.landingPageEntryImageCaptioning,
            ),
          ),
        ),
      ),
    );
    final Widget details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        InkWell(
          onTap: () => context.go(entry.getRoutingName()),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(label, style: text.headlineMedium),
          ),
        ),
        const SizedBox(height: 4),
        FutureBuilder<int?>(
          future: loadReadingMinutes(entry.filePath),
          builder: (BuildContext context, AsyncSnapshot<int?> minutes) => Text(
            <String>[
              '${shared.lastModified} ${entry.lastModified}',
              if (minutes.data case final int m) l10n.homeReadingTime(m),
            ].join(' · '),
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            FilledButton.tonalIcon(
              onPressed: () => context.go(entry.getRoutingName()),
              icon: const Icon(Icons.arrow_forward, size: 18),
              iconAlignment: IconAlignment.end,
              label: Text(shared.visitBlogEntry),
            ),
            if (repo != null)
              TextButton.icon(
                onPressed: () => BrowserHelper.launchInBrowser(repo!),
                icon: const FaIcon(FontAwesomeIcons.github, size: 18),
                label: Text(l10n.homeSourceCode),
              ),
          ],
        ),
        const SizedBox(height: 8),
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
    return HoverCard(
      padding: EdgeInsets.all(wide ? 28 : 16),
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox(width: 320, child: image),
                const SizedBox(width: 40),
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
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(6),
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
