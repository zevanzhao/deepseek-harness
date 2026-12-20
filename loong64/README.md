# DeepSeek Harness for LoongArch64 (loong64)

Native LoongArch64 build of [DeepSeek Harness](https://github.com/deepseek-ai/deepseek-harness)
tag **`dsh-v0.3.0-rc.4`**, plus the patches, build scripts and packaging recipes.

Built on a Loongson 3B6000 (Debian forky/sid, loong64/la64v1.0, glibc 2.43).

## Status

| Component | Status | Notes |
| --- | --- | --- |
| CLI (`dsh`) | ✅ works | `dsh --version` → `0.3.0-rc.4` |
| Web UI (`dsh web`) | ✅ works | `/` → 200 after token login; all 8 build gates pass |
| Native system addons | ✅ works | `landlock-run` static musl binary, glibc+musl flock, `system.node` |
| SQLite / sharp / koffi / node-pty | ✅ works | system `node:sqlite`, sharp 0.35.5 + libvips 8.18.7, koffi 3.1.1, pty spawn |
| Desktop (Electron) | ⚠️ blocked / not shipped | upstream wants Electron 44.11.5; loong64 has 43.7.7 and no `node-addon-native-custom-loader` package. See [docs/STATUS.md](docs/STATUS.md). |

## Releases

Artifacts for `0.3.0-rc.4`:

- `deepseek-harness_0.3.0-rc.4_loong64.deb` — installs `/usr/bin/dsh`, uses system `nodejs >= 24.22.3`
- `deepseek-harness-linux-loong64-0.3.0-rc.4.tar.gz` — standalone, embeds portable Node.js 24.24.0
- `deepseek-harness-linux-loong64-0.3.0-rc.4.tar.xz` — same as tar.gz, xz-compressed
- `RELEASE_NOTES.md`, `SHA256SUMS`

## Install

```sh
# Debian package (apt resolves nodejs and libraries)
sudo apt install ./deepseek-harness_0.3.0-rc.4_loong64.deb
dsh --version
dsh web

# or standalone archive (no system Node.js required)
tar -xJf deepseek-harness-linux-loong64-0.3.0-rc.4.tar.xz
cd deepseek-harness
./check-deps.sh
./dsh --version
./dsh web
```

See [docs/INSTALL.md](docs/INSTALL.md) and [docs/DEPENDENCIES.md](docs/DEPENDENCIES.md).

## What works

- CLI profiles and `dsh plugin`, `--dump-config`, etc.
- `dsh web` local Web UI (token login, static bundles, API/websocket server).
- Native system module: static `landlock-run` (Landlock probe: `fully enforced`),
  glibc/musl flock N-API addons, `node-addon-system-linux-loong64`.
- `node-pty` built for loong64 (spawns a shell under a PTY).
- `sharp` 0.35.5 with `@img/sharp-linux-loong64` and bundled libvips 8.18.7.
- `koffi`, `node:sqlite` (Node 24 built-in), WebAssembly/client bundles from `pnpm run build`.
- LoongArch64 native packages: oxlint, rolldown 1.1.1/1.2.7, lightningcss 1.33.0,
  lefthook 2.1.12, node-addon-require-builtin 0.1.10, koffi 3.1.1.

## Known limitations

- **Desktop is not included.** Upstream Electron 44.11.5 has no loong64 build;
  `darkyzhou/electron-loong64` has 43.7.7 (Node 24.21.0, glibc >= 2.42), and
  `node-addon-native-custom-loader` has no loong64 package. A community port
  for rc.3 (`acdcGGE/dsh_desktop-loong64`) shows the additional work needed
  (custom loader patch, loong64 runtime lock, LibreOffice WASM fallback,
  source-built sherpa-onnx, Python wheels). It is a separate port beyond the
  CLI/Web delivery.
- The tar archives bundle the official Node unofficial-builds v24.24.0 loong64
  tarball; node-pty references GLIBC_2.42, so new-world glibc >= 2.42 is
  required.
- Do not use upstream auto-updaters; there is no loong64 release feed.
- `pnpm deploy` in pnpm 11.28.5 omits workspace peer packages; the build uses
  a trimmed workspace + `pnpm install --prod` instead (see build docs).

## Build

Full instructions, patch list, native addon details and packaging notes:
[docs/BUILD-loong64.md](docs/BUILD-loong64.md).

Build results and verification: [docs/STATUS.md](docs/STATUS.md).

One-shot build on a prepared LoongArch64 machine:

```sh
bash loong64/build-all.sh
```

The source port is committed on branch `loong64-dsh-v0.3.0-rc.4`; the combined
patch is also available at `loong64/patches/dsh-v0.3.0-rc.4-loong64.patch`.
