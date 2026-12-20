#!/bin/bash
# Build the deb, tar.gz and tar.xz and write SHA256SUMS.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
source "$HERE/config.sh"
OUTDIR="$OUT/$DSH_VERSION"
mkdir -p "$OUTDIR"
bash "$HERE/pack-deb.sh" "$RUNTIME" "$OUTDIR"
bash "$HERE/pack-tar.sh" "$RUNTIME" "$NODE_PORTABLE" "$OUTDIR"
(
  cd "$OUTDIR"
  sha256sum "deepseek-harness_${DSH_VERSION}_loong64.deb" \
    "deepseek-harness-linux-loong64-${DSH_VERSION}.tar.gz" \
    "deepseek-harness-linux-loong64-${DSH_VERSION}.tar.xz" > SHA256SUMS
  sha256sum -c SHA256SUMS
)
[ -f "$HERE/../docs/RELEASE_NOTES.md" ] && cp -f "$HERE/../docs/RELEASE_NOTES.md" "$OUTDIR/RELEASE_NOTES.md"
ls -lh "$OUTDIR"
