#!/bin/bash
# Fetch the self-contained Node.js 24.24.0 loong64 build for the tar archives.
# Debian's /usr/bin/node links against libnode and loads externalized builtins
# from /usr/share/nodejs, so it cannot simply be copied into a tarball. The
# official Node "unofficial-builds" loong64 tarball is self-contained (it only
# links libc/libm and has no /usr/share/nodejs dependency).
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
source "$HERE/config.sh"

if [ -x "$NODE_PORTABLE/bin/node" ] && "$NODE_PORTABLE/bin/node" -v | grep -q "v$NODE_VERSION"; then
  "$NODE_PORTABLE/bin/node" -v
  exit 0
fi

mkdir -p "$DOWNLOADS" "$TOOLCHAIN"
tarball="$DOWNLOADS/node-v$NODE_VERSION-linux-loong64.tar.xz"
if [ ! -f "$tarball" ]; then
  curl ${DSH_PROXY:+-x "$DSH_PROXY"} -fSL \
    "https://unofficial-builds.nodejs.org/download/release/v$NODE_VERSION/node-v$NODE_VERSION-linux-loong64.tar.xz" \
    -o "$tarball"
fi
echo "$NODE_SHA256  $tarball" | sha256sum -c -
rm -rf "$NODE_PORTABLE"
tar -xJf "$tarball" -C "$TOOLCHAIN"
"$NODE_PORTABLE/bin/node" -v
