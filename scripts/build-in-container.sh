#!/usr/bin/env bash
# build-in-container.sh [--canvaskit] - CI's web build in the family image; FLUTTER_VERSION installs that Flutter first, ENGINE picks the engine.
set -euo pipefail

# KATAGLYPHIS_REPO_ROOT and ANTFRASTRUCTURE_DIR come from the synced bootstrap.
# shellcheck source=/dev/null
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/antfrastructure.sh"

case "$*" in
  "") PHASE=build-web-wasm ;;
  --canvaskit) PHASE=build-web-canvaskit ;;
  *)
    echo "Usage: $0 [--canvaskit]" >&2
    exit 2
    ;;
esac

CONTAINER_CMD="bash scripts/ci-container-steps.sh ${PHASE}"
if [ -n "${FLUTTER_VERSION:-}" ]; then
  # A version and its checksum are one pin: without FLUTTER_SDK_SHA256 the installer stops and names both.
  CONTAINER_CMD="FLUTTER_SDK_SHA256='${FLUTTER_SDK_SHA256:-}' bash third_party/ANTfrastructure/linux/scripts/05-frameworks/flutter/setup-flutter.sh --arch x64 --version '${FLUTTER_VERSION}' --dir /opt && ${CONTAINER_CMD}"
fi

# Only when asked: unset, the runner takes the engine of this host.
ENGINE_ARGS=()
[ -z "${ENGINE:-}" ] || ENGINE_ARGS=(--engine "${ENGINE}")

exec bash "$(antfrastructure_path linux/scripts/run-in-ci-image.sh)" \
  "${KATAGLYPHIS_REPO_ROOT}" "${ENGINE_ARGS[@]}" -- bash -c "${CONTAINER_CMD}"
