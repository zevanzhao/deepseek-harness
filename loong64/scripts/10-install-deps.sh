#!/bin/bash
# Install host build prerequisites and the standalone pnpm tarball.
# The apt step is intentionally only a check: run the printed command as root.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
source "$HERE/config.sh"

missing=()
for p in nodejs libnode-dev musl-tools; do
  if ! dpkg -s "$p" >/dev/null 2>&1; then missing+=("$p"); fi
done
if [ "${#missing[@]}" -gt 0 ]; then
  echo "Missing Debian packages: ${missing[*]}" >&2
  echo "Run: sudo apt update && sudo apt install -y ${missing[*]}" >&2
  exit 1
fi

/usr/bin/node -v
test -f /usr/include/node/node_api.h
command -v musl-gcc >/dev/null

mkdir -p "$PNPM_HOME_DIR" "$DOWNLOADS"
if [ ! -f "$PNPM_HOME_DIR/bin/pnpm.cjs" ]; then
  tgz="$DOWNLOADS/pnpm-$PNPM_VERSION.tgz"
  if [ ! -f "$tgz" ]; then
    curl ${DSH_PROXY:+-x "$DSH_PROXY"} -fSL \
      "https://registry.npmjs.org/pnpm/-/pnpm-$PNPM_VERSION.tgz" -o "$tgz"
  fi
  tar -xzf "$tgz" -C "$PNPM_HOME_DIR" --strip-components=1
fi

mkdir -p "$TOOLCHAIN/bin"
cat > "$TOOLCHAIN/bin/pnpm" <<EOF
#!/bin/sh
exec /usr/bin/node "$PNPM_HOME_DIR/bin/pnpm.cjs" "\$@"
EOF
chmod 755 "$TOOLCHAIN/bin/pnpm"
"$TOOLCHAIN/bin/pnpm" --version
