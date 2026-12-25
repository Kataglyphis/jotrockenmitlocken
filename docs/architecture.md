# Architecture

How the app is put together: pages and routing, the web shell, fonts and licences, storage and the
platform folders. Most building blocks are ANThology's, the shared Flutter package in
`third_party/ANThology`.

## Pages and routing

- Every route is a `(page widget, config)` pair, returned by `getAllPagesWithConfigs` in
  `lib/Routing/jotrockenmitlocken_router.dart`. The config extends ANThology's `StatefulBranchInfoProvider`,
  which supplies `getRoutingName()`. A nav-bar config (`NavBarPageConfig`) adds the `NavigationDestination`.
  ANThology's `RoutesCreator` builds the GoRouter from the pairs.
- `KataglyphisAppShell` holds app-wide state with `setState`. Its router survives theme, locale and
  breakpoint changes; `AppAttributesScope` updates the pages without discarding their state.
- The layout switches between one and two columns at the breakpoints in
  `third_party/ANThology/lib/constants.dart`.
- Blog posts render through ANThology's `markdown_widget` page. Book, film and game reviews use
  `assets/settings/my_two_cents_settings.json` and ANThology's `MyTwoCentsConfig`.
- File buttons use ANThology's `FileActions`: browser downloads, native open and save dialogs, and a
  localized message when an action fails.
- `test/app_layout_test.dart` hands the routes and the app factory to ANThology's dev-only
  `anthology_test_support`. OmniAccelerANT runs the same layout cases. In both themes, the first screen of every
  main page also meets the guidelines for tap targets, labels and contrast. The four lists come from
  `dummy_assets/data/`, on a deploy too.

## The pages

The home page lives in `lib/Pages/HomePage/`. It opens on the sky a *Cataglyphis* desert ant
navigates by. `shaders/sky_compass.frag` draws the sky's polarization as a fisheye. The sun follows
the pointer. `polarization.dart` holds the same model in Dart, for the tests and for engines without
runtime shaders. The blog's entries follow in the order of `blog_settings.json`, as ANThology's
`BlogEntries`. Every page uses ANThology's `kataglyphisTheme`, which `lib/main.dart`
hands to the shell as its `themeBuilder`. It keeps the shell's font and the colour chosen in the shell. The disc
uses theme colours.

The sun starts where it stands now. `solar_position.dart` computes it with NOAA's formulas. The
place is a guess from the time zone. The page asks for no location. A slider runs the day.

The lists of quotes, books, films and games are ANThology's `CsvCollectionPage`.
`lib/Pages/DataPage/collections.dart` describes each one: its file, its texts, its columns and its order.

Ctrl+K or Cmd+K opens a command palette over every page (`lib/CommandPalette/`). It lists the pages,
the blog entries and the profiles. ANThology's shell adds it through `overlayBuilder`, and ANThology builds
the commands that OmniAccelerANT has too.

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

The skills on the page "About me" lead to projects. The collector writes up to three repositories per
skill into the same file. A repository matches by a GitHub topic, or by at least 10 % or 100 KB of code
in the language. Archived repositories come last. `skills` in the profile's `projects.json` overrides
this for a skill. ANThology's `SkillTable` draws the card.

## The web shell

- `web/css/` and `web/javascript/` are copies of the hub's `shared/web/`, declared in
  `.antfrastructure-shared.manifest`. The lint gates' `shared-config` check fails an edit here: change
  them in the hub and run `sync-shared-config.sh --repo-root . --write`.
- `web/.htaccess` is the hub's Apache template under this repo's header.
- `web/index.html` keeps the shell's markup and script order (`test/unit/web_html_test.dart`). ANThology's
  app shell removes the start screen once it has drawn a page. The colours are DocumANTation's
  (`web/css/brand.css`) and follow the browser's light or dark scheme.
- The app icons are in `web/app-icons/`, never `web/icons/`: the production Apache maps `/icons/` to its
  own directory ([getting-started.md § App icons](getting-started.md#app-icons)).

## Nothing loads from Google

- Every web build passes `--no-web-resources-cdn`, so the engine comes from `canvaskit/` on this site.
- `pubspec.yaml` declares a `Roboto` family from ANThology's TTF, which the engine would otherwise fetch
  from fonts.gstatic.com.
- `web/flutter_bootstrap.js` sets `fontFallbackBaseUrl: "fallback-fonts/"`, where `scripts/build-web.sh` puts
  the hub's locked Noto chunks
  ([hub README](https://github.com/Kataglyphis/ANTfrastructure/blob/develop/linux/webserver/README.md#fallback-fonts-from-the-site)).
- The CSP names no other host. The smoke test (`CHECK_LOCAL_ENGINE`, `CHECK_FALLBACK_FONTS`) and the
  console capture (`--forbid-host`) fail a regression.

## Fonts and licences

- Montserrat and Roboto come from the anthology package.
- The licences page lists the fallback fonts' OFL notice (ANThology's `registerFallbackFontLicenses`), the app's
  `LICENSE` (`lib/project_license.dart`) and Roboto's text. A new bundled third-party file adds its text
  through ANThology's `registerAssetLicense`.

## Storage

- `/sqliteTest` runs SQLite in memory: ANThology's `loadSqlite3()` gets no IndexedDB name. A name, once
  shipped, is permanent, since a new one opens an empty database in every visitor's browser.
- `bash scripts/setup-sqlite3-wasm.sh` fetches `sqlite3.wasm` into `web/`, untracked, before a web run. The
  version and its SHA256 come from the hub's `versions.env`.

## Localization

ARB files in `lib/l10n/` (template: `app_en.arb`) generate `app_localizations*.dart`. Run
`flutter gen-l10n` after every ARB edit; never hand-edit the generated Dart.

## Platform folders and Android

- `ios/`, `macos/`, `android/`, `windows/` and `linux/` hold platform boilerplate.
- Android follows OmniAccelerANT's setup: AGP's built-in Kotlin, with the KGP in
  `android/settings.gradle.kts` declared but never applied. The image's `/opt/android-sdk` is read-only,
  so `android/build.gradle.kts` applies the hub's [`image-sdk.gradle`](../third_party/ANTfrastructure/docs/addon-images.md#an-app-builds-on-the-images-sdk-parts).
  It takes the compile SDK, build tools, NDK and CMake from the image. It stands above `evaluationDependsOn`,
  which evaluates `:app` at once.
- The nightly run builds the Android and the Linux app ([ci.md § The native apps](ci.md#the-native-apps)).
  Nothing builds `windows/`, `ios/` and `macos/`, so a fault there stays unseen.
- A pull request builds no APK. The Dart checks' artefacts gate validates the Android manifest and launcher
  resources there.
