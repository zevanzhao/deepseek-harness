#!/bin/bash
# Install dependencies and build the rc.4 artifacts on LoongArch64.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
source "$HERE/config.sh"

cd "$SRC"
export PATH="/usr/bin:$TOOLCHAIN/bin:$PATH"
export CI=true
export NODE_OPTIONS="$DSH_NODE_OPTIONS"
export npm_config_nodedir=/usr
export https_proxy="${https_proxy:-${DSH_PROXY:-}}"
export http_proxy="${http_proxy:-${DSH_PROXY:-}}"
export HTTPS_PROXY="${HTTPS_PROXY:-${DSH_PROXY:-}}"
export HTTP_PROXY="${HTTP_PROXY:-${DSH_PROXY:-}}"

/usr/bin/node -v
pnpm --version
test -f /usr/include/node/node_api.h
command -v musl-gcc >/dev/null

pnpm install --frozen-lockfile --config.engine-strict=false \
  --network-concurrency="$DSH_NETWORK_CONCURRENCY" \
  --child-concurrency="$DSH_CHILD_CONCURRENCY"

# Build the Landlock launcher and both flock libc variants, plus the native addon.
pnpm exec tsx native/system/scripts/build.ts

# Build all artifacts (host compiler, host bundle, desktop bundle, client, web).
pnpm exec tsx scripts/build.ts --stage-dsh-docs --scope artifacts
