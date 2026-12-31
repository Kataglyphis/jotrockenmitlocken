# Continuous integration

What each workflow runs, how the site is deployed and checked, and how to repeat a step locally. When
the family's lanes run: the hub's
[ci-build-triggers.md](https://github.com/Kataglyphis/ANTfrastructure/blob/develop/docs/ci-build-triggers.md#the-consumer-lanes).

## Workflows

| Workflow | When | What it runs |
| --- | --- | --- |
| `release.yml` | By hand on `develop`; push to `main` | [The release](#the-release) |
| `web.yml` | Pull request; `nightly.yml` and `release.yml` call it | On a pull request: the Dart checks, one WASM build and its smoke test. Called: lint gates, Dart checks, the web build and its FTP deploy, the live-site check, frame timings, the docs site |
| `nightly.yml` | Nightly, when `develop` moved; by hand | `web.yml` on `develop` and [the native apps](#the-native-apps), then the `Nightly verdict` |
| `codeql.yml` | Weekly, push to `main`, by hand | The hub's CodeQL workflow over Actions, JavaScript/TypeScript and Python |
| `lint-gates.yml` | Push and pull request, `main` and `develop` | The hub's lint gates, then the suites in `scripts/tests/` |
| `python-static.yml` | Push and pull request, `main` and `develop` | The hub's Ruff and ty check |
| `python-refactor.yml` | By hand | A refactor preview of one Python file; publishes nothing |
| `code-quality-report.yml` | Push and pull request, `main` and `develop` | The hub's quality report |
| `security-audit.yml` | Push and pull request on `main` and `develop`, weekly | The hub's lockfile audit |
| `submodule-pins.yml` | A change under `third_party/` or `.gitmodules` | The hub's pin suite |
| `renovate-entrypoint.yml` | Push and pull request, `main` and `develop` | The hub's check of the Renovate wrapper and config; no upgrade |

## The web workflow

The workflows follow the family's
[three tiers](https://github.com/Kataglyphis/ANTfrastructure/blob/develop/docs/branch-and-release-strategy.md#nightly).
A pull request runs only `web.yml`'s `check` job: `ci-container-steps.sh` `dart-checks`, `build-web-wasm` and
`smoke-test`, without the WebDAV content or a secret. A push to `develop` no longer deploys: `nightly.yml` calls the full
`web.yml` once a night, and so the dev domains and the docs site follow `develop` within a day. Each push gate runs only
for `main` and `develop` and cancels an older run of the same ref, but never one on `develop`.

Called by `nightly.yml` or `release.yml`, `web.yml` runs these jobs, in this order:

1. `lint`: the same as `lint-gates.yml`. `build` needs it, so a failure stops the deploy before it starts. CI, the push
   hook and a run by hand read the gates' switches in the `[lint-gates]` table of `quality-report.toml`.
2. `build`: the WebDAV sync, then the Dart checks: format, analyze, VM tests with coverage, the `lib/`
   floor (`DART_COVERAGE_MIN` in `scripts/ci-container-steps.sh`), the suites again in Chrome and the
   hub's web artefacts gate.
3. Still in `build`: `scripts/build-web.sh`, and the smoke test. The script makes the release build in an
   empty `build/web`, adds the fallback fonts, shrinks the fonts and gives each file a version. The smoke
   test also checks the shared shell, the local engine and the fallback fonts.
4. Still in `build`: the FTP deploy. `develop` deploys WASM and CanvasKit to the dev domains; `main` deploys WASM to
   the production domain, but only [without a candidate](#the-release).
5. `perf` and `docs` run beside `build` and wait for neither.

- The live-site check runs after each upload: `scripts/check-live-site.py <url>` loads every route in
  Chrome. It fails on a console error, a CSP block, a third-party host, a file of `build/web` not served
  with 200, or a `version.json` that is not the build's. It cannot undo the upload: red means the site
  is broken now. On `develop` it checks the WASM domain before the CanvasKit build replaces `build/web`;
  the URLs come from the `DEV_WASM_SITE_URL` and `DEV_SITE_URL` secrets.
- The `perf` job runs `integration_test/performance_test.dart` on the Linux profile build under Xvfb
  (`ci-container-steps.sh perf`). The hub's `frontend-perf-report` action compares it with the median
  of `develop`'s last 20 runs: +25 % warns, a doubled average or 90th-percentile build time fails once
  3 runs exist.
- The `docs` job calls the hub's
  [`build-docs.yml`](https://github.com/Kataglyphis/ANTfrastructure/blob/develop/docs/docs-sites.md)
  with `builder: markdown` and `api: dartdoc`: the README and `docs/` are the site, the API reference
  sits under `api/`. The hub adds its `.htaccess` and 404 page,
  fails on a dead internal link or anchor, and publishes with the `DOC_WEBSITE_*` secrets.
- Every Dart and Flutter step runs in the family Linux image through the hub's `prepare-linux-ci-host`
  and `run-in-linux-container` actions. No image tag is written here: the steps inherit the actions'
  default. Each step is a fresh container, so each phase of `scripts/ci-container-steps.sh` calls the
  hub's `flutter_lane_prepare_env`.
- The lint job and the FTP deploy steps run on the host. The repo has no `GHCR_PAT`: the image is pulled
  anonymously.
- The WebDAV sync runs in the image, on its pinned CPython. `run-in-linux-container` passes the four
  secrets on by name (`-e WEBDAV_PASSWORD`), so no value is on a command line. Outside the image the
  script stops with exit 2.

## The release

Every push to `main` is a release and needs a new version in `pubspec.yaml` with its CHANGELOG section. The site is
[built once](https://github.com/Kataglyphis/ANTfrastructure/blob/develop/docs/release-build-once.md):

1. `gh workflow run release.yml --ref develop -f candidate=true` runs `web.yml` on `develop`. It shows the site on the
   dev domains and keeps the same files as the upload `main-site`.
2. The owner looks at the dev domain and moves `main` to exactly that commit by fast-forward.
3. `main` tags `v<version>`, uploads the kept files to the production domain and checks the live site.

- The site has the WebDAV content of the candidate's run. A post that came later needs a new candidate.
- When the upload fails, the tag stands already: rerun the failed job.
- Without a candidate, `main` runs `web.yml` first and deploys what it builds.

## The native apps

The `native` job of `nightly.yml` builds the Android and the Linux app in release mode, each on its own
runner. A pull request and a release do not build them.

| App | Phase of `ci-container-steps.sh` | Image | What it proves |
| --- | --- | --- | --- |
| Android | `build-apk` | The family image's `android` add-on | Gradle, the plugins and the Dart code build an arm64-v8a APK |
| Linux | `build-linux` | The family image | The bundle builds and loads `libgcc_s` ahead of Flutter's engine |

- A failed build turns the `Nightly verdict` red, like a failed website lane. One app's failure does not stop the other.
- The job uploads nothing. It has no signing key, so Gradle signs the APK with a debug key. The build has no
  WebDAV content.
- It does not start the apps. The `perf` job starts the Linux app in profile mode.
- The versions of the SDK parts come from the image ([architecture.md](architecture.md#platform-folders-and-android)).
- To build them by hand: `gh workflow run nightly.yml --ref <branch> -f force=true`. The run also calls
  `web.yml`, which deploys the dev domains only from `develop`.

## Scripts

Every script under `scripts/` is a thin wrapper over the hub; fix behaviour in the hub, never in the
wrapper.

| Wrapper | Delegates to |
| --- | --- |
| `build-web.sh` | The hub's `flutter_build_web`, `fetch-fallback-fonts.py` and `version-web-build.py`; CI, the container and the nginx test build with it |
| `build-in-container.sh` | The hub's `run-in-ci-image.sh`, for CI's build phases; with `FLUTTER_VERSION` and `FLUTTER_SDK_SHA256` it installs that Flutter first |
| `ci-container-steps.sh` | The phases `web.yml` and `nightly.yml` run in the image, over `flutter_lane_prepare_env` |
| `run-dart-checks.sh` | The hub's Flutter gate, `flutter_checks.sh` |
| `integration-smoke-test.sh` | The hub's Flutter-web smoke test |
| `run-nginx-integration-test.sh` | The hub's `flutter-nginx-integration-test.sh`; runs `build-web.sh` only without `build/web`, sets the CSP hosts |
| `capture_console_errors.py` | The hub's console-error test over every route; a Google host fails it |
| `check-live-site.py` | The hub's `check-live-site.js`, over the routes, posts, reviews and every file of `build/web` |
| `run-lint-gates.sh` | The hub's `run-lint-gates.sh` |
| `scripts/linux/pre-push-checks.sh` | The hub's `run-tests.sh`, over the suites in `scripts/tests/` |
| `setup-sqlite3-wasm.sh` | The hub's SHA256-verified `sqlite3.wasm` fetcher |
| `renovate-local.sh` | The hub's Renovate CLI over every manager; CI never applies upgrades |
| `sync-webdav-content.sh` | The hub's `python_uv.sh` and `webdav-download.sh` at the `WEBDAVCLIENT_REF` pin |

`scripts/` is flat because CI is Linux-only; only the push hook's file has to be in `scripts/linux/`. The copied
bootstrap and its Git-mode companion live in `scripts/lib/`, as `.antfrastructure-shared.manifest` declares.

## End-to-end tests

Not in CI. `scripts/capture_console_errors.py` drives a real headless browser and captures console
logs, page errors and runtime exceptions. Its prerequisites and the failures that look like something
else are the hub's:
[the browser smoke test](https://github.com/Kataglyphis/ANTfrastructure/blob/develop/linux/webserver/README.md#prerequisites-for-the-browser-smoke-test)
and [its troubleshooting](https://github.com/Kataglyphis/ANTfrastructure/blob/develop/linux/webserver/README.md#troubleshooting-the-browser-smoke-test).
Playwright's `playwright install chromium` fails on ARM64; flatpak Chromium works everywhere.
