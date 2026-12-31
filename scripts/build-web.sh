#!/usr/bin/env bash
# build-web.sh [--canvaskit] - the site as it is deployed, in an emptied build/web, by the flutter on PATH; CI, the local container and the nginx test build with it.
set -euo pipefail

# The submodule path and the not-found guard come from the synced bootstrap.
# shellcheck source=/dev/null
source "$(cd "$(dirname "$0")" && pwd)/lib/antfrastructure.sh"
antfrastructure_source linux/scripts/05-frameworks/flutter/lane-prologue.sh

case "$*" in
  "") renderer=(--wasm) ;;
  --canvaskit) renderer=() ;;
  *)
    echo "Usage: $0 [--canvaskit]" >&2
    exit 2
    ;;
esac

BUILD_DIR="${KATAGLYPHIS_REPO_ROOT}/build/web"
cd "${KATAGLYPHIS_REPO_ROOT}"

# Per-user config, so per-container: enable web in the container that builds.
flutter config --enable-web
# web/sqlite3.wasm is untracked, so every build fetches the pinned, checked copy.
bash scripts/setup-sqlite3-wasm.sh
# The WASM and the CanvasKit bundle never mix, nor do two builds.
rm -rf "${BUILD_DIR}"
# Every engine file from this site, none from Google's CDN.
flutter_build_web "${renderer[@]}" --no-web-resources-cdn
# The engine's emoji and symbol fonts, where web/flutter_bootstrap.js's fontFallbackBaseUrl points.
python3 "$(antfrastructure_path linux/scripts/05-frameworks/flutter/fetch-fallback-fonts.py)" --dest "${BUILD_DIR}/fallback-fonts"
# Every declared font loads before the first frame; Roboto keeps only what the site can show (about 600 KB less).
python3 scripts/subset-web-fonts.py "${BUILD_DIR}" "${KATAGLYPHIS_REPO_ROOT}"
# Browsers keep .js and .wasm for a year (web/.htaccess), so each build needs new addresses.
python3 "$(antfrastructure_path linux/scripts/05-frameworks/flutter/version-web-build.py)" "${BUILD_DIR}"
