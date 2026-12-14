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
  `anthology_test_support`. OmniAccelerANT runs the same layout cases.

## The web shell

- `web/css/` and `web/javascript/` are copies of the hub's `shared/web/`, declared in
  `.antfrastructure-shared.manifest`. The lint gates' `shared-config` check fails an edit here: change
  them in the hub and run `sync-shared-config.sh --repo-root . --write`.
- `web/.htaccess` is the hub's Apache template under this repo's header.
- `web/index.html` keeps the shell's markup and script order (`test/unit/web_html_test.dart`). `main()`
  removes the loading overlay with ANThology's `dismissBootOverlay()`.
- The app icons are in `web/app-icons/`, never `web/icons/`: the production Apache maps `/icons/` to its
  own directory ([getting-started.md § App icons](getting-started.md#app-icons)).

## Nothing loads from Google

- Every web build passes `--no-web-resources-cdn`, so the engine comes from `canvaskit/` on this site.
- `pubspec.yaml` declares a `Roboto` family from ANThology's TTF, which the engine would otherwise fetch
  from fonts.gstatic.com.
- `web/flutter_bootstrap.js` sets `fontFallbackBaseUrl: "fallback-fonts/"`, where both build phases put
  the hub's locked Noto chunks
  ([hub README](https://github.com/Kataglyphis/ANTfrastructure/blob/develop/linux/webserver/README.md#fallback-fonts-from-the-site)).
- The CSP names no other host. The smoke test (`CHECK_LOCAL_ENGINE`, `CHECK_FALLBACK_FONTS`) and the
  console capture (`--forbid-host`) fail a regression.

## Fonts and licences

- Montserrat and Roboto come from the anthology package.
- The licences page lists the fallback fonts' OFL notice (`lib/fallback_font_licenses.dart`), the app's
  `LICENSE` (`lib/project_license.dart`) and Roboto's text. A new bundled third-party file adds its text
  through ANThology's `registerAssetLicense`.

## Storage

- `/sqliteTest` runs SQLite in memory: ANThology's `loadSqlite3()` gets no IndexedDB name. A name, once
  shipped, is permanent, since a new one opens an empty database in every visitor's browser.
- `bash scripts/setup-sqlite3-wasm.sh` fetches `web/sqlite3.wasm`, untracked, before a web run. The
  version and its SHA256 come from the hub's `versions.env`.

## Localization

ARB files in `lib/l10n/` (template: `app_en.arb`) generate `app_localizations*.dart`. Run
`flutter gen-l10n` after every ARB edit; never hand-edit the generated Dart.

## Platform folders and Android

- `ios/`, `macos/`, `android/`, `windows/` and `linux/` hold platform boilerplate.
- Android follows OmniAccelerANT's setup: AGP's built-in Kotlin, with the KGP in
  `android/settings.gradle.kts` declared but never applied. The image's `/opt/android-sdk` is read-only,
  so `android/build.gradle.kts` pins compileSdk, build-tools and the NDK to what it ships.
- No CI lane builds the APK; `flutter build apk --release` in the family image is the check. The Dart
  checks' artefacts gate still validates the Android manifest and launcher resources.
