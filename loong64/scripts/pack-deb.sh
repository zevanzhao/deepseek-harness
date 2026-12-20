#!/bin/bash
# Package the CLI/Web runtime as a Debian package.
# Usage: pack-deb.sh [runtime-dir] [out-dir] [arch]
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
source "$HERE/config.sh"
RUNTIME="${1:-$RUNTIME}"
OUT="${2:-$OUT}"
ARCH="${3:-loong64}"
NAME=deepseek-harness
VER="$DSH_VERSION"
DOCS="$HERE/../docs"
mkdir -p "$OUT"
STAGE_ROOT="${DSH_STAGE_ROOT:-${TMPDIR:-/tmp}}"
WORK="$(mktemp -d "$STAGE_ROOT/dsh-deb-work.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT

mkdir -p "$WORK/DEBIAN" "$WORK/usr/lib/$NAME/runtime" "$WORK/usr/bin" \
  "$WORK/usr/share/doc/$NAME"
if ! cp -al "$RUNTIME/." "$WORK/usr/lib/$NAME/runtime/" 2>/dev/null; then
  rm -rf "$WORK/usr/lib/$NAME/runtime"; mkdir -p "$WORK/usr/lib/$NAME/runtime"
  cp -a "$RUNTIME/." "$WORK/usr/lib/$NAME/runtime/"
fi
cat > "$WORK/usr/bin/dsh" <<'WRAP'
#!/bin/sh
exec /usr/bin/node /usr/lib/deepseek-harness/runtime/apps/cli/lib/bin.js "$@"
WRAP
chmod 755 "$WORK/usr/bin/dsh"
ln -s dsh "$WORK/usr/bin/deepseek-harness"
for f in DEPENDENCIES.md INSTALL.md; do
  [ -f "$DOCS/$f" ] && install -m644 "$DOCS/$f" "$WORK/usr/share/doc/$NAME/$f"
done
cat > "$WORK/usr/share/doc/$NAME/copyright" <<'CPR'
Format: https://www.debian.org/doc/packaging-manuals/copyright-format/1.0/
Upstream-Name: DeepSeek Harness
Source: https://github.com/deepseek-ai/deepseek-harness
Files: *
Copyright: 2026 DeepSeek
License: MIT
 Permission is hereby granted, free of charge, to any person obtaining a copy
 of this software and associated documentation files (the "Software"), to deal
 in the Software without restriction, including without limitation the rights
 to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 copies of the Software, and to permit persons to whom the Software is
 furnished to do so, subject to the following conditions:
 .
 The above copyright notice and this permission notice shall be included in all
 copies or substantial portions of the Software.
 .
 THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
 SOFTWARE.
CPR
SIZE="$(du -sk "$WORK/usr" | awk '{print $1}')"
cat > "$WORK/DEBIAN/control" <<CTRL
Package: $NAME
Version: $VER
Section: devel
Priority: optional
Architecture: $ARCH
Maintainer: zevanzhao <yafanzhao@163.com>
Installed-Size: $SIZE
Depends: nodejs (>= 24.22.3), ca-certificates, libc6 (>= 2.42), libstdc++6, libgcc-s1
Homepage: https://github.com/deepseek-ai/deepseek-harness
Description: DeepSeek Harness CLI and Web UI (LoongArch64 build)
 DeepSeek Harness is a terminal-first AI agent harness. This package contains
 the dsh CLI and its local Web UI, built natively for LoongArch64 (loong64)
 from the dsh-v$VER source tree with LoongArch64 platform patches.
 It uses the system Node.js runtime (>= 24.22.3).
CTRL
dpkg-deb --build --root-owner-group "$WORK" "$OUT/${NAME}_${VER}_${ARCH}.deb" >/dev/null
echo "built $OUT/${NAME}_${VER}_${ARCH}.deb"
