#!/usr/bin/env bash
# ci-container-steps.sh <phase> - one CI step per phase, each in a fresh container, so the prologue re-establishes state.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# The submodule path and the not-found guard come from the synced bootstrap.
# shellcheck source=/dev/null
source "${SCRIPT_DIR}/lib/antfrastructure.sh"

antfrastructure_source linux/scripts/05-frameworks/flutter/lane-prologue.sh
antfrastructure_source linux/scripts/01-core/http-readiness.sh

usage() {
  echo "Usage: $0 <dart-checks|build-web-wasm|smoke-test|build-web-canvaskit|perf>" >&2
}

# The floor sits under the 76.1 % of lib/ measured on 2026-10-21 without the WebDAV content.
DART_COVERAGE_MIN=74

container_prologue() {
  # flutter_lane_prepare_env returns non-zero rather than exiting, so the exit is spelled here.
  flutter_lane_prepare_env "${FLUTTER_DIR:-/opt/flutter}" || exit 1
  cd "${KATAGLYPHIS_REPO_ROOT}"
}

# web/sqlite3.wasm is untracked, so every phase that tests or builds the web app fetches the pinned, checked copy.
fetch_sqlite3_wasm() {
  bash "${KATAGLYPHIS_REPO_ROOT}/scripts/setup-sqlite3-wasm.sh"
}

phase_dart_checks() {
  fetch_sqlite3_wasm
  bash "${KATAGLYPHIS_REPO_ROOT}/scripts/run-dart-checks.sh"
  bash "$(antfrastructure_path linux/scripts/05-frameworks/flutter/check-dart-coverage.sh)"     --min "${DART_COVERAGE_MIN}" --lcov "${KATAGLYPHIS_REPO_ROOT}/build/coverage/lcov.info"     --repo-root "${KATAGLYPHIS_REPO_ROOT}"
  # Again in the image's Chrome, where the site runs; the @TestOn('vm') files read the checkout and sit out.
  flutter test --platform chrome
  # The icons sit in web/app-icons/: Apache's default Alias /icons/ hides a site's own icons/.
  python3 "$(antfrastructure_path linux/scripts/05-frameworks/flutter/check-web-artefacts.py)"     --repo-root "${KATAGLYPHIS_REPO_ROOT}" --icons-dir app-icons
}

# The engine's emoji and symbol fonts, where web/flutter_bootstrap.js's fontFallbackBaseUrl points.
fetch_fallback_fonts() {
  python3 "$(antfrastructure_path linux/scripts/05-frameworks/flutter/fetch-fallback-fonts.py)"     --dest "${KATAGLYPHIS_REPO_ROOT}/build/web/fallback-fonts"
}

# Every declared font loads before the first frame; Roboto keeps only what the site can show (about 600 KB less).
subset_web_fonts() {
  python3 "${KATAGLYPHIS_REPO_ROOT}/scripts/subset-web-fonts.py" "${KATAGLYPHIS_REPO_ROOT}/build/web" "${KATAGLYPHIS_REPO_ROOT}"
}

# Browsers keep .js and .wasm for a year (web/.htaccess), so each build needs new addresses.
version_web_build() {
  python3 "$(antfrastructure_path linux/scripts/05-frameworks/flutter/version-web-build.py)" "${KATAGLYPHIS_REPO_ROOT}/build/web"
}

phase_build_web_wasm() {
  # Per-user config, so per-container: enable web in the container that builds.
  flutter config --enable-web
  fetch_sqlite3_wasm
  # Every engine file from this site, none from Google's CDN (owner, 2026-10-21).
  flutter_build_web --wasm --no-web-resources-cdn
  fetch_fallback_fonts
  subset_web_fonts
  version_web_build
}

phase_build_web_canvaskit() {
  flutter config --enable-web
  # Drop the WASM output so the bundles never mix; no -f, since a missing build/web means the WASM build never ran.
  rm -r "${KATAGLYPHIS_REPO_ROOT}/build/web/"
  fetch_sqlite3_wasm
  flutter_build_web --no-web-resources-cdn
  fetch_fallback_fonts
  subset_web_fonts
  version_web_build
}

SERVER_PID=""
stop_http_server() {
  # A server that already exited has failed the smoke test on its own.
  if [ -n "${SERVER_PID}" ] && kill -0 "${SERVER_PID}" 2>/dev/null; then
    kill "${SERVER_PID}"
  fi
}

phase_smoke_test() {
  local base_url="http://localhost:8080"
  cd "${KATAGLYPHIS_REPO_ROOT}/build/web"
  python3 -m http.server 8080 --bind 127.0.0.1 &
  SERVER_PID=$!
  trap stop_http_server EXIT
  cd "${KATAGLYPHIS_REPO_ROOT}"

  # wait_for_http returns rather than exits when the server never comes up.
  wait_for_http "${base_url}/" "http.server (pid ${SERVER_PID})" || exit 1

  bash "${KATAGLYPHIS_REPO_ROOT}/scripts/integration-smoke-test.sh" "${base_url}"
}

# Frame timings in profile mode on the Linux desktop build, into out/perf/frontend.json for the frontend-perf-report action.
phase_perf() {
  xvfb-run -a flutter drive --profile -d linux     --driver=test_driver/perf_driver.dart --target=integration_test/performance_test.dart
}

if [ "$#" -ne 1 ]; then
  echo "Error: exactly one phase argument required (got: $#)." >&2
  usage
  exit 2
fi

PHASE="$1"
container_prologue
case "${PHASE}" in
  dart-checks) phase_dart_checks ;;
  build-web-wasm) phase_build_web_wasm ;;
  smoke-test) phase_smoke_test ;;
  build-web-canvaskit) phase_build_web_canvaskit ;;
  perf) phase_perf ;;
  *)
    echo "Error: unknown phase: ${PHASE}" >&2
    usage
    exit 2
    ;;
esac
