#!/bin/bash
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
bash "$HERE/scripts/10-install-deps.sh"
bash "$HERE/scripts/20-build-portable-node.sh"
bash "$HERE/scripts/30-build.sh"
bash "$HERE/scripts/40-assemble-runtime.sh"
bash "$HERE/scripts/50-package.sh"
