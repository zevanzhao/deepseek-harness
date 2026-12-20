#!/bin/bash
# Assemble the trimmed production CLI/Web runtime tree.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
source "$HERE/config.sh"

export PATH="/usr/bin:$TOOLCHAIN/bin:$PATH"
export NODE_OPTIONS="$DSH_NODE_OPTIONS"
export npm_config_nodedir=/usr
export https_proxy="${https_proxy:-${DSH_PROXY:-}}"
export http_proxy="${http_proxy:-${DSH_PROXY:-}}"
export HTTPS_PROXY="${HTTPS_PROXY:-${DSH_PROXY:-}}"
export HTTP_PROXY="${HTTP_PROXY:-${DSH_PROXY:-}}"

python3 "$HERE/assemble-runtime.py" "$SRC" "$RUNTIME"

cd "$RUNTIME"
pnpm install --prod --no-frozen-lockfile --ignore-scripts \
  --config.engine-strict=false \
  --network-concurrency="$DSH_NETWORK_CONCURRENCY" \
  --child-concurrency="$DSH_CHILD_CONCURRENCY"

# node-pty's native binding is built during the full workspace install; copy
# the LoongArch64 build into the production virtual store.
SRC_NODE_PTY="$(find "$SRC/node_modules/.pnpm" -maxdepth 4 -type d -path '*node-pty*/node_modules/node-pty' | head -1)"
DST_NODE_PTY="$(find "$RUNTIME/node_modules/.pnpm" -maxdepth 4 -type d -path '*node-pty*/node_modules/node-pty' | head -1)"
[ -n "$SRC_NODE_PTY" ] && [ -n "$DST_NODE_PTY" ]
mkdir -p "$DST_NODE_PTY/build"
cp -a "$SRC_NODE_PTY/build/Release" "$DST_NODE_PTY/build/"
(
  cd "$RUNTIME/packages/subprocess/subprocess-local"
  /usr/bin/node scripts/ensure-spawn-helper.mjs
)

# Prune build-only material while keeping lib/types/*.js (typert imports it at runtime).
python3 "$HERE/prune-runtime.py" "$RUNTIME"

# Smoke test.
/usr/bin/node "$RUNTIME/apps/cli/lib/bin.js" --version
