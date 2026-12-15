# Getting started

Running jotrockenmitlocken locally, where the build and test commands are, and the known issues.
How the content is laid out and published: [publishing-posts.md](publishing-posts.md).

## Prerequisites

Flutter ([online documentation](https://flutter.dev/docs)). CI takes Flutter from the family Linux
image, not from a local install ([AGENTS.md § 4](../AGENTS.md#cicd-githubworkflowswebyml)).

## Run the web server locally for debugging

```bash
git clone --recurse-submodules --branch develop https://github.com/Kataglyphis/jotrockenmitlocken.git
cd jotrockenmitlocken
flutter run -d web-server --profile --web-port 8080 --web-hostname 0.0.0.0
```

> **Note**: a local run shows only the sample blog that ships with the ANThology package; the
> book/film/... critics and data tables stay empty. Their source content .md files are my
> intellectual property and visible only to me. The Flutter/Dart source code is **open source**.

CI pulls that content off WebDAV before it builds (`scripts/sync-webdav-content.sh`, with the four
WebDAV credentials it holds as repository secrets).

## Build, test, dependency upgrades

Every command is in [AGENTS.md § 5](../AGENTS.md#5-build-run-test): the Dart gate CI runs, the
lint gates, the content sync, the WASM and CanvasKit web builds, the two end-to-end tests,
`flutter gen-l10n`, and Renovate as a local CLI over every dependency manager this tree has (the
two submodule gitlinks in `.gitmodules` and `pubspec.yaml` among them). Why Renovate runs as a
local CLI, and the full workflow:
[ANTfrastructure's `dependency-updates.md`](https://github.com/Kataglyphis/ANTfrastructure/blob/develop/docs/dependency-updates.md).

## Shared scripts

Before adding a Bash or PowerShell helper, search this repository and its direct submodules,
including ANTfrastructure. Reuse or extend the shared owner with site-specific arguments;
[AGENTS.md](https://github.com/Kataglyphis/jotrockenmitlocken/blob/develop/AGENTS.md)
holds the contributor rule.

## Pages and file actions

The home page lives in `lib/Pages/HomePage/`. It opens on the sky a *Cataglyphis* desert ant
navigates by. `shaders/sky_compass.frag` draws the sky's polarization as a fisheye. The sun follows
the pointer. `polarization.dart` holds the same model in Dart, for the tests and for engines without
runtime shaders. The blog's entries follow in the order of `blog_settings.json`. Their
`landingPageAlignment` no longer places them. Every page uses the Kataglyphis theme from ANThology's
shell. The site sets no theme, font or colour of its own. The disc uses theme colours.

The sun starts where it stands now. `solar_position.dart` computes it with NOAA's formulas. The
place is a guess from the time zone. The page asks for no location. A slider runs the day.

Ctrl+K or Cmd+K opens a command palette over every page (`lib/CommandPalette/`). It lists the pages,
the blog entries and the profiles. ANThology's shell adds it through `overlayBuilder`.

The page "Under the hood" (`/underTheHood`) shows real numbers about the work. On every deploy,
`web.yml` runs `scripts/collect_engineering_stats.py`. It reads the public repositories from GitHub
and counts the hub's mutations and test suites. The result is `assets/settings/engineering_stats.json`.
A failed fetch keeps the committed file. Run the script by hand to refresh it locally.

The page "Neurons you can touch" (`/neurons`) reads a drawn digit in the browser. The net has 784
inputs, 64 hidden neurons and 10 outputs. `lib/Pages/DigitPage/digit_net.dart` runs it in Dart.
`scripts/train_digit_model.py` trains it on MNIST in the CI image. It writes int8 weights to
`assets/models/`. It also writes `test/fixtures/digit_samples.json`. A test checks the Dart port
against it. Retrain only to change the net. The MNIST licence (CC BY-SA 3.0) covers the weights.

The page "An ant colony" (`/colony`) runs 600 ants in plain Dart. The model is in
`lib/Pages/ColonyPage/colony_sim.dart`. Each ant smells three spots ahead and lays scent. It walks
straight to what it sees close by. Scent fades and blurs, so only busy trails last. The page starts
paused when the system asks for less motion. A tap puts down food.

The page "Projects" (`/projects`) shows the featured projects. The Kataglyphis profile lists them
in `third_party/Kataglyphis/profile/projects.json`. The collector fetches each image into `assets/projects/`. Names,
descriptions, docs links and checks come from GitHub. OmniAccelerANT links to its live web app.

Changing language, theme or window size keeps the current route and page state. Localized
Markdown and skills reload their selected asset without remounting the page. File buttons use
ANThology's browser actions or native open/save dialogs and show feedback if an action fails.

The app's layout test registers ANThology's dev-only widget contracts. The same cases run in
OmniAccelerANT, including real bottom-navigation and appearance-button taps.

## App icons

The web icons live in `web/app-icons/`, not Flutter's `web/icons/`: the production host's Apache
maps `/icons/` to its own icon directory, so every file there answered 404. The hub's web
artefacts gate fails a `web/icons/` again ([`failure-modes.md`](https://github.com/Kataglyphis/ANTfrastructure/blob/develop/docs/failure-modes.md)).
`flutter_launcher_icons` writes only `web/icons/`, so its web generator is off. To regenerate the
web icons from `assets/icons/kataglyphis_app_icon.png`:

1. Set `flutter_launcher_icons: web: generate: true` in `pubspec.yaml` and run
   `dart run flutter_launcher_icons`.
2. Move its output: `mv web/icons/* web/app-icons/ && rmdir web/icons`.
3. Restore `web/manifest.json` and `pubspec.yaml` (`git checkout -- web/manifest.json pubspec.yaml`):
   the generator points the manifest back at `icons/`.
4. Re-encode the PNGs to 8 bits, as the artefacts gate's message says.

## Known issues

- The old `flutter_highlighter` patch is no longer needed: the unused dependency was removed
  from ANThology. Code blocks render through `markdown_widget`.
- `flutter_markdown` (note from 2024): not in a stable version. I edited its blockquote section by
  hand to centre it, and upstream had an open issue on building a `MarkdownBuilder` for a
  blockquote. Markdown now renders through `markdown_widget`, and `flutter_markdown` is no longer
  a dependency.

## Android launcher validation

The existing shared Flutter artifact gate checks Android launcher resources and the manifest
alongside web assets. CI does not currently build an APK.

## Literature

Flutter/Dart:

- [Johannes Milke](https://www.youtube.com/@JohannesMilke)
- [Package repository for Dart and Flutter apps](https://pub.dev/)
- [Official Flutter web example](https://flutter.github.io/samples/material_3.html)
