#!/bin/bash
# Common paths and versions for the DeepSeek Harness LoongArch64 build.
# Every path can be overridden with the matching DSH_* environment variable.
set -euo pipefail

export DSH_VERSION="${DSH_VERSION:-0.3.0-rc.4}"
export DSH_TAG="${DSH_TAG:-dsh-v$DSH_VERSION}"
export NODE_VERSION="${NODE_VERSION:-24.24.0}"
export PNPM_VERSION="${PNPM_VERSION:-11.28.5}"
export NODE_SHA256="${NODE_SHA256:-d190bfc0421dc23ac04cfc4d97780a335c967eabd059954a119f16be5cf353d8}"

export PREFIX="${PREFIX:-$HOME/dsh-loong64}"
# By default the source tree is this repository (loong64/scripts/config.sh).
export SRC="${DSH_SRC:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
export RUNTIME="${DSH_RUNTIME:-$PREFIX/runtime}"
export OUT="${DSH_OUT_DIR:-$PREFIX/out}"
export TOOLCHAIN="${DSH_TOOLCHAIN:-$PREFIX/toolchain}"
export NODE_PORTABLE="${DSH_NODE_DIR:-$TOOLCHAIN/node-v$NODE_VERSION-linux-loong64}"
export PNPM_HOME_DIR="${DSH_PNPM_DIR:-$TOOLCHAIN/pnpm}"
export DOWNLOADS="${DSH_DOWNLOADS:-$PREFIX/downloads}"

# Optional HTTP proxy for fetching tarballs on machines without direct access.
export DSH_PROXY="${DSH_PROXY:-}"

# Keep the build friendly to machines sharing CPU/RAM with a VM.
export DSH_JOBS="${DSH_JOBS:-4}"
export DSH_NODE_OPTIONS="${DSH_NODE_OPTIONS:---max-old-space-size=4096}"
export DSH_NETWORK_CONCURRENCY="${DSH_NETWORK_CONCURRENCY:-4}"
export DSH_CHILD_CONCURRENCY="${DSH_CHILD_CONCURRENCY:-2}"
