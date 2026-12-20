#!/bin/sh
# Check the runtime libraries needed by the bundled Node and native modules.
# This archive carries Node.js itself; the host only needs glibc/libstdc++.
set -u
ROOT="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
NODE="$ROOT/node/bin/node"
MISSING_FILE="${TMPDIR:-/tmp}/dsh-missing-libs.$$"
trap 'rm -f "$MISSING_FILE"' EXIT
: > "$MISSING_FILE"

if [ ! -x "$NODE" ]; then
  echo "ERROR: bundled Node not found at $NODE" >&2
  exit 1
fi

if ! "$NODE" -v >/dev/null 2>&1; then
  echo "ERROR: bundled Node cannot start on this system." >&2
  ldd "$NODE" 2>&1 | grep "not found" >&2 || ldd "$NODE" 2>&1 >&2 || true
  echo "This build needs new-world loong64 glibc >= 2.42 and libstdc++6/libgcc-s1." >&2
  echo "On Debian/loong64 try: sudo apt install libc6 libstdc++6 libgcc-s1" >&2
  exit 1
fi

check_ldd() {
  file="$1"
  [ -f "$file" ] || return 0
  ldd "$file" 2>&1 | grep -E "not found" >> "$MISSING_FILE"
}

check_ldd "$NODE"
check_ldd "$ROOT/runtime/native/system/packages/linux-loong64/bin/glibc/system.node"
check_ldd "$ROOT/runtime/native/system/packages/linux-loong64/bin/musl/system.node"
for f in $(find "$ROOT/runtime/node_modules/.pnpm" -type f \
  \( -name "pty.node" -o -name "sharp-linux-loong64*.node" -o -name "libvips-cpp.so*" \) 2>/dev/null); do
  check_ldd "$f"
done

if [ -s "$MISSING_FILE" ]; then
  echo "ERROR: missing shared libraries or symbol versions:" >&2
  sort -u "$MISSING_FILE" | sed 's/^/  - /' >&2
  echo "On Debian/loong64 try: sudo apt install libc6 libstdc++6 libgcc-s1" >&2
  exit 1
fi

GLIBC_VER="$(ldd --version 2>/dev/null | sed -n '1s/.* //p')"
echo "OK: bundled Node $("$NODE" -v), glibc ${GLIBC_VER:-unknown}, and native modules have all required libraries."
