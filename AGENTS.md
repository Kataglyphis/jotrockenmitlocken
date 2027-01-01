# AGENTS.md

Rules and commands for coding agents and contributors in jotrockenmitlocken. The hub owns the family-wide
rules, such as reusing the hub before writing a helper, one-line why-comments, `rg` and Renovate. Read them
in [rules for every family repository](third_party/ANTfrastructure/AGENTS.md#rules-for-every-family-repository).

## 1. What this project is

The personal blog of Jonas Heinle (Kataglyphis): a responsive Flutter/Dart web app, deployed to
jonasheinle.de. Blog posts and thesis PDFs are private: `scripts/sync-webdav-content.sh` pulls them off
WebDAV at build time. Of the content, the tree tracks only the CV PDFs under `assets/documents/cv/` and
the settings JSON under `assets/settings/`.

| Path | What lives there |
| --- | --- |
| `lib/main.dart` | Entry: `dismissBootOverlay`, the settings files through `SettingsLoader`, `KataglyphisAppShell` |
| `lib/Pages/` | This app's pages (about me, data, documents) and `jotrockenmitlocken_screen_configurations.dart` |
| `lib/Routing/` | `JotrockenMitLockenRoutes`: nav-bar and data pages; footer, blog, review and error pages are ANThology's |
| `lib/l10n/` | The German, English and French ARB files and the generated Dart |
| `web/` | `index.html`, `manifest.json`, `flutter_bootstrap.js`, `app-icons/`; `css/` and `javascript/` are the hub's |
| `integration_test/`, `test_driver/` | Frame timings for the `perf` job |
| `scripts/` | Thin wrappers over hub scripts ([docs/ci.md § Scripts](docs/ci.md#scripts)) |
| `dummy_assets/` | Samples that nothing bundles; `test/app_layout_test.dart` reads the lists |
| `third_party/ANThology/` | The shared Flutter package: app shell, settings, shared pages, Markdown, layout, routing, widgets |
| `third_party/ANTfrastructure/` | The hub: every reusable script, container recipe and build doc |

## 2. What ANTfrastructure owns — links only

Start at [`third_party/ANTfrastructure/docs/INDEX.md`](third_party/ANTfrastructure/docs/INDEX.md): it maps
each topic to its owning page. When this file contradicts the hub, the hub wins.

| Topic | Where |
| --- | --- |
| Flutter-web smoke and console tests, their prerequisites | [webserver README](third_party/ANTfrastructure/linux/webserver/README.md#reusable-flutter-web-helpers) |
| Running a command in the family CI image | [shared-script-libraries.md § run-in-ci-image.sh](third_party/ANTfrastructure/docs/shared-script-libraries.md#run-in-ci-imagesh--run-a-command-in-the-ci-image) |
| Dependency upgrades | [dependency-updates.md](third_party/ANTfrastructure/docs/dependency-updates.md) |
| The FTP publish action | [ftp-deploys.md](third_party/ANTfrastructure/docs/ftp-deploys.md) |
| The docs site's lane | [docs-sites.md](third_party/ANTfrastructure/docs/docs-sites.md) |

## 3. Critical invariant: submodule pins

- Build only against the recorded gitlinks; `git submodule update --checkout --recursive` restores them. A
  wanted drift moves the gitlink and fixes the fallout in the same change.
- Clone with `--recurse-submodules`. Without the hub the wrappers stop with
  `Error: ANTfrastructure file not found: …`; run `git submodule update --init --recursive third_party/ANTfrastructure`.
- For the newest code, run `bash third_party/ANTfrastructure/linux/scripts/git-sync-branches.sh` (`--dry-run`
  first) ([adopting § Putting every checkout on its branch](third_party/ANTfrastructure/docs/adopting-in-a-new-project.md#putting-every-checkout-on-its-branch)).
- `third_party/ANThology` is a path dependency: a pin bump must keep `flutter pub get` resolving.
- `go_router` stands here at ANThology's and OmniAccelerANT's range. Move all three together: disjoint ranges
  make pub refuse the bump.
- `lint-gates.yml` runs the hub's pin suite; it does not check the `go_router` coupling.
- A change adds a file to `changelog.d/` and leaves `CHANGELOG.md` alone ([how](third_party/ANTfrastructure/docs/changelog-entries.md)).
- Workflows resolve the hub's actions at `@develop`: push a hub change before the change that needs it.

## 4. Pitfalls specific to this project

- Never edit `web/css/` or `web/javascript/`: they are the hub's `shared/web/`; change them there and sync
  ([architecture.md § The web shell](docs/architecture.md#the-web-shell)).
- Keep `index.html`'s markup and script order; `test/unit/web_html_test.dart` pins it.
- Load nothing from Google: build with `--no-web-resources-cdn` and keep the CSP to this site
  ([architecture.md](docs/architecture.md#nothing-loads-from-google)).
- Keep the app icons in `web/app-icons/`, never `web/icons/`
  ([getting-started.md § App icons](docs/getting-started.md#app-icons)).
- Never give `loadSqlite3()` an IndexedDB name: a shipped name is permanent
  ([architecture.md § Storage](docs/architecture.md#storage)).
- Run `flutter gen-l10n` after every ARB edit; never hand-edit the generated Dart.
- Format `git ls-files '*.dart'`, never `.`: a recursive walk format-checks `third_party/ANThology`
  ([hub § dart format](third_party/ANTfrastructure/docs/cpp-and-python-tooling.md#dart-format-the-tracked-files-in-the-floors-style)).
- Add a route as a `(page widget, config)` pair in `getAllPagesWithConfigs`
  ([architecture.md § Pages and routing](docs/architecture.md#pages-and-routing)).
- Add a bundled third-party file's licence through ANThology's `registerAssetLicense`.
- Keep the shared Flutter artefact gate in the Dart checks: it validates the Android manifest and launcher
  resources. A pull request builds no APK.
- Touch `ios/`, `macos/`, `android/`, `windows/` or `linux/` only when asked.
- Expect no real content locally: without the WebDAV secrets the app shows ANThology's sample blog and
  empty tables.
- Run `bash scripts/setup-sqlite3-wasm.sh` once before a web run. `sqlite3.wasm` is untracked.

## 5. Build, run, test

Run every check locally first, in the family image
([run it locally first](third_party/ANTfrastructure/docs/consumer-image-contract.md#run-it-locally-first)).
Without Flutter on the host, run a step in the image:
`bash third_party/ANTfrastructure/linux/scripts/run-in-ci-image.sh . -- bash scripts/ci-container-steps.sh dart-checks`.

| Task | Command | Runs in |
| --- | --- | --- |
| Dart gate | `bash scripts/run-dart-checks.sh` | CI image or host with Flutter |
| CI's whole Dart phase: coverage floor, Chrome, artefacts | `bash scripts/ci-container-steps.sh dart-checks` | CI image |
| Lint gates | `bash scripts/run-lint-gates.sh` | host |
| Script suites | `bash scripts/linux/pre-push-checks.sh` | host |
| Frame timings | `bash scripts/ci-container-steps.sh perf` | CI image |
| The Linux app, as built nightly | `bash scripts/ci-container-steps.sh build-linux` | CI image |
| The Android app, as built nightly | `bash scripts/ci-container-steps.sh build-apk` | CI image's [`android` add-on](third_party/ANTfrastructure/docs/addon-images.md#the-android-add-on-latest-android) |
| Web release build, as deployed | `bash scripts/build-web.sh` | CI image, or host with Flutter and fontTools |
| The same build without Flutter on the host | `bash scripts/build-in-container.sh` | host with nerdctl, docker or wslc |
| Local web server | `flutter run -d web-server --profile --web-port 8080 --web-hostname 0.0.0.0` | host |
| HTTP smoke test | `bash scripts/run-nginx-integration-test.sh` | host with nerdctl or docker |
| Browser console test | `python3 scripts/capture_console_errors.py` | host ([prerequisites](docs/ci.md#end-to-end-tests)) |
| Docs site | `DOCS_BUILDER=markdown DOCS_API=dartdoc bash third_party/ANTfrastructure/linux/scripts/docs-site.sh build` | CI image |
| Pull the blog content | `bash scripts/sync-webdav-content.sh`, with the four `WEBDAV_*` variables | CI image |
| What is behind | `bash scripts/renovate-local.sh` | host |

- Turn on the hooks once per clone:
  `git config core.hooksPath "$(git rev-parse --show-toplevel)/third_party/ANTfrastructure/shared/linux/templates/git-hooks"`.
- After any code change, `bash scripts/run-dart-checks.sh` must pass with zero findings: CI runs it with
  zero tolerance, and a failure blocks the deploy.
- Before a commit, the HTTP smoke test and the browser console test must both exit 0.
- Program: `jotrockenmitlocken`, the web app.
- Workflows, each described in [docs/ci.md](docs/ci.md#workflows): `web.yml`, `release.yml`, `lint-gates.yml`,
  `python-refactor.yml`, `code-quality-report.yml`. Three run on a timer: `nightly.yml`, `codeql.yml`
  and `security-audit.yml`.

## 6. Docs owned by this repo

| Page | Topic |
| --- | --- |
| [README.md](README.md) | The overview, and the docs site's start page; `dart doc` shows it too, so its links are absolute GitHub URLs |
| [docs/getting-started.md](docs/getting-started.md) | Running it locally, app icons, literature |
| [docs/architecture.md](docs/architecture.md) | Pages, routing, the web shell, fonts, storage, platform folders |
| [docs/publishing-posts.md](docs/publishing-posts.md) | The content layout, publishing a post or a review, localization |
| [docs/ci.md](docs/ci.md) | Every workflow, the deploy and its checks, the script wrappers |

- A new page gets a row in the README's documentation table. The row is its card and its place in the
  sidebar. [How the site is laid out](https://github.com/Kataglyphis/ANTfrastructure/blob/develop/docs/docs-site-structure.md).
- A page that restates a hub page fails `doc-dupes --against-hub`: link the hub instead.
