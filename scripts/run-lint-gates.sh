#!/usr/bin/env bash
# run-lint-gates.sh - the hub lint aggregator over this repo, with the switches of quality-report.toml's [lint-gates] table.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# The submodule path and the not-found guard come from the synced bootstrap.
# shellcheck source=/dev/null
source "${SCRIPT_DIR}/lib/antfrastructure.sh"

# No arguments: a gate that can be skipped from the command line is not a gate.
if [ "$#" -gt 0 ]; then
  echo "Error: $0 takes no arguments (got: $*)." >&2
  exit 2
fi

antfrastructure_exec linux/scripts/run-lint-gates.sh "${KATAGLYPHIS_REPO_ROOT}"
