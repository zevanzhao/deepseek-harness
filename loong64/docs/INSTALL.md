# Install and run

## Debian / Ubuntu (LoongArch64)

```sh
sudo apt install ./deepseek-harness_0.3.0-rc.4_loong64.deb
dsh --version
dsh web
```

`dsh web` prints a URL with a one-time login token. Open it in a browser on the
same machine (or forward the port over SSH). The default profile listens on a
loopback interface; use `dsh web --help` for `--host`, `--port`, `--no-open`,
TLS and trusted-host options.

The package installs the runtime under `/usr/lib/deepseek-harness/runtime` and
the launcher at `/usr/bin/dsh` (also `/usr/bin/deepseek-harness`). It uses the
system `/usr/bin/node` (requires Node.js >= 24.22.3).

## Standalone archive (bundled Node.js)

```sh
tar -xJf deepseek-harness-linux-loong64-0.3.0-rc.4.tar.xz
cd deepseek-harness
./check-deps.sh
./dsh --version
./dsh web --no-open --host 127.0.0.1 --port 3000
```

The archive contains its own Node.js v24.24.0 under `node/bin/node`; no system
Node.js installation is required. Add `deepseek-harness/bin` to `PATH` to run
`dsh` from anywhere:

```sh
export PATH="$PWD/bin:$PATH"
dsh --version
```

The optional `.tar.gz` archive contains the same files.

## Where user data lives

Profiles, configuration, sessions and credentials are stored under the user's
DeepSeek Harness home (normally `~/.dsh` / XDG config directories). Packages do
not install machine-wide configuration; each user configures models/API keys
on first run or through the Web UI.

## Notes

- Do not use an upstream auto-updater with this build: there is no official
  loong64 release feed.
- If the 3D/WebGL parts of the Web UI fail on a Loongson 7A2000 / loonggpu-dc
  desktop, the browser (not the DSH server) is responsible for GPU rendering;
  use software rendering or a different browser if needed.
