#!/bin/bash
# Fetch the upstream rc.4 source tree and apply the LoongArch64 port.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
source "$HERE/config.sh"

mkdir -p "$(dirname "$SRC")" "$DOWNLOADS" "$TOOLCHAIN" "$OUT"

if [ ! -d "$SRC/.git" ]; then
  git clone --depth 1 --branch "$DSH_TAG" \
    https://github.com/deepseek-ai/deepseek-harness.git "$SRC"
fi

if ! git -C "$SRC" apply --reverse --check "$HERE/../patches/dsh-v$DSH_VERSION-loong64.patch" >/dev/null 2>&1; then
  if git -C "$SRC" apply --check "$HERE/../patches/dsh-v$DSH_VERSION-loong64.patch" >/dev/null 2>&1; then
    git -C "$SRC" apply "$HERE/../patches/dsh-v$DSH_VERSION-loong64.patch"
  else
    echo "warning: LoongArch64 patch is neither applied nor cleanly applicable; assuming the checked-out branch already contains the port" >&2
  fi
fi

git -C "$SRC" rev-parse --short HEAD
