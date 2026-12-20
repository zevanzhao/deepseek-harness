#!/bin/bash
# Package the self-contained CLI/Web archive with a portable LoongArch64 Node.
# Usage: pack-tar.sh [runtime-dir] [node-dir] [out-dir]
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
source "$HERE/config.sh"
RUNTIME="${1:-$RUNTIME}"
NODE_DIR="${2:-$NODE_PORTABLE}"
OUT="${3:-$OUT}"
VER="$DSH_VERSION"
DOCS="$HERE/../docs"
mkdir -p "$OUT"
STAGE_ROOT="${DSH_STAGE_ROOT:-${TMPDIR:-/tmp}}"
WORK="$(mktemp -d "$STAGE_ROOT/dsh-tar-work.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT
APPDIR="$WORK/deepseek-harness"
mkdir -p "$APPDIR/bin" "$APPDIR/node/bin" "$APPDIR/runtime" "$APPDIR/docs"

if ! cp -al "$RUNTIME/." "$APPDIR/runtime/" 2>/dev/null; then
  rm -rf "$APPDIR/runtime"; mkdir -p "$APPDIR/runtime"
  cp -a "$RUNTIME/." "$APPDIR/runtime/"
fi
install -m755 "$NODE_DIR/bin/node" "$APPDIR/node/bin/node"
for candidate in "$NODE_DIR/LICENSE" "$NODE_DIR/share/doc/node/LICENSE" "$HERE/../../LICENSE"; do
  if [ -f "$candidate" ]; then
    install -m644 "$candidate" "$APPDIR/node/LICENSE"
    break
  fi
done
cat > "$APPDIR/bin/dsh" <<'WRAP'
#!/bin/sh
# Resolve symlinks (root ./dsh and user PATH symlinks) before locating the app.
SELF="$0"
while [ -L "$SELF" ]; do
  DIR="$(CDPATH= cd -- "$(dirname -- "$SELF")" && pwd)"
  SELF="$(readlink "$SELF")"
  case "$SELF" in
    /*) ;;
    *) SELF="$DIR/$SELF" ;;
  esac
done
BIN_DIR="$(CDPATH= cd -- "$(dirname -- "$SELF")" && pwd)"
ROOT="$(CDPATH= cd -- "$BIN_DIR/.." && pwd)"
exec "$ROOT/node/bin/node" "$ROOT/runtime/apps/cli/lib/bin.js" "$@"
WRAP
chmod 755 "$APPDIR/bin/dsh"
ln -s bin/dsh "$APPDIR/dsh"
install -m755 "$HERE/packaging/check-deps.sh" "$APPDIR/check-deps.sh"
for f in DEPENDENCIES.md INSTALL.md; do
  [ -f "$DOCS/$f" ] && install -m644 "$DOCS/$f" "$APPDIR/docs/$f"
done

XZ_OPT="${XZ_OPT:--T4}" tar --owner=0 --group=0 -czf "$OUT/deepseek-harness-linux-loong64-$VER.tar.gz" -C "$WORK" deepseek-harness
XZ_OPT="${XZ_OPT:--T4}" tar --owner=0 --group=0 -cJf "$OUT/deepseek-harness-linux-loong64-$VER.tar.xz" -C "$WORK" deepseek-harness
echo "built $OUT/deepseek-harness-linux-loong64-$VER.tar.gz and .tar.xz"
