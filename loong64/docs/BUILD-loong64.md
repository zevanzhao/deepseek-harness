# Building DeepSeek Harness 0.3.0-rc.4 on LoongArch64

Target: Loongson 3B6000, Debian forky/sid, loong64 (la64v1.0), glibc 2.43.
Upstream tag: `dsh-v0.3.0-rc.4` (`22a53e17`).

## Toolchain

| Component | Version | Notes |
| --- | --- | --- |
| Node.js (build/runtime, deb) | 24.24.0 (`/usr/bin/node`) | Debian package |
| libnode-dev | matching 24.24.0 | provides `/usr/include/node/node_api.h` |
| musl-tools | Debian forky | `musl-gcc` for `landlock-run` + musl flock |
| pnpm | 11.28.5 | standalone tarball run with `/usr/bin/node` |
| Node.js (tar runtime) | 24.24.0 portable | official unofficial-builds loong64 tarball, self-contained |
| Electron (Desktop, experimental) | 43.7.7 loong64 | upstream asks for 44.11.5; see Desktop section |

```sh
sudo apt update
sudo apt install -y nodejs libnode-dev musl-tools
```

## Source patches (LoongArch64)

The port lives in `loong64/patches/dsh-v0.3.0-rc.4-loong64.patch` and is also
committed on the `loong64-dsh-v0.3.0-rc.4` branch. It contains:

- `.npmrc`: loong64 registries for `@img`, `@oxlint`, `@oxlint-tsgolint` and
  `@rolldown`.
- `package.json`: root optionalDependencies for the loong64 prebuilt packages
  (`lefthook-linux-loong64` 2.1.12, `lightningcss-linux-loong64-gnu` 1.33.0,
  `node-addon-require-builtin-linux-loong64-gnu` 0.1.10).
- `pnpm-workspace.yaml`: `packageExtensions` adding loong64 optional binaries
  for `oxlint@1.81.0`, `oxlint-tsgolint@7.0.2001`, `rolldown@1.1.1`,
  `rolldown@1.2.7` and `sharp@0.35.5`; the sharp patch entry;
  `forceLegacyDeploy: true`.
- `patches/sharp@0.35.5.patch`: loong64 sharp loading fix.
- `native/system/packages/linux-loong64/`: package manifest/metadata for the
  loong64 `@deepseek-ai/node-addon-system-linux-loong64` optional package
  (providing `landlock-run`, `bin/glibc/system.node`, `bin/musl/system.node`).
- `native/system/packages/entry/package.json`: add the loong64 optional
  dependency.
- `pnpm-lock.yaml`: regenerated for rc.4 with the loong64 packages (the rc.2
  lockfile from the reference fork is not reused).

The reference for the original rc.2 port is
`https://github.com/loong64/deepseek-harness` branch
`loong64-dsh-v0.3.0-rc.2`; versions were aligned to rc.4 (notably
`node-addon-require-builtin` 0.1.10).

## Build

Run from the repository root on the loong64 machine. Use a proxy if needed:
`export DSH_PROXY=http://127.0.0.1:7890`.

```sh
bash loong64/scripts/10-install-deps.sh   # checks apt packages + installs pnpm tarball
bash loong64/scripts/20-build-portable-node.sh
bash loong64/scripts/30-build.sh
bash loong64/scripts/40-assemble-runtime.sh
bash loong64/scripts/50-package.sh
```

Or run the steps individually:

```sh
export PATH=/usr/bin:$TOOLCHAIN/bin:$PATH
export CI=true NODE_OPTIONS=--max-old-space-size=4096 npm_config_nodedir=/usr

pnpm install --frozen-lockfile --config.engine-strict=false \
  --network-concurrency=4 --child-concurrency=2
pnpm exec tsx native/system/scripts/build.ts
pnpm exec tsx scripts/build.ts --stage-dsh-docs --scope artifacts
```

`pnpm install` needs `npm_config_nodedir=/usr`: otherwise node-gyp tries to
download Node headers from nodejs.org and fails behind some proxies. The build
gate suite (native addon, Host Typert, host compiler/bundle, Desktop bundle,
client compiler/bundle, Web build) passed 8/8 on 3B6000 in ~9 minutes with
`DSH_GATE_CONCURRENCY=2`.

### Native system binaries

`pnpm run build:native-system` only passes `--host-addon-only`, i.e. it builds
`system.node` but skips `landlock-run` and the musl flock variant. Run the full
script instead:

```sh
pnpm exec tsx native/system/scripts/build.ts
# build: built linux-loong64/bin/landlock-run
# build: built linux-loong64/bin/glibc/system.node
# build: built linux-loong64/bin/musl/system.node
```

The resulting `landlock-run` is a static LoongArch64 binary (`landlock: fully
enforced` from `--probe`).

### Portable Node for the tar archives

Debian's `/usr/bin/node` is dynamically linked against `libnode.so.137` and
loads externalized builtins from `/usr/share/nodejs`; copying it alone cannot
work on a machine without Debian's nodejs. The build fetches the official Node
"unofficial-builds" loong64 archive instead:

```sh
https://unofficial-builds.nodejs.org/download/release/v24.24.0/node-v24.24.0-linux-loong64.tar.xz
# sha256 d190bfc0421dc23ac04cfc4d97780a335c967eabd059954a119f16be5cf353d8
```

That binary is self-contained (`ldd` shows only `libc.so.6` and `libm.so.6`,
max symbol `GLIBC_2.38`, no `/usr/share/nodejs` strings), `process.version` is
v24.24.0, and `node:sqlite`/`fetch` work. `20-build-portable-node.sh`
downloads, verifies and extracts it into the toolchain directory.

### Trimmed production runtime

`pnpm deploy` in pnpm 11.28.5 drops workspace peer packages (about 50
`@deepseek-ai/*` packages were missing and `dsh` failed with
`ERR_MODULE_NOT_FOUND` for `@deepseek-ai/cordis` and
`@deepseek-ai/cordis-plugin-group`). Instead, `40-assemble-runtime.sh`:

1. Copies the workspace closure reachable from `@deepseek-ai/dsh`
   (dependencies + optionalDependencies + peerDependencies; 392 of 477
   workspace packages), plus the root files.
2. Strips `devDependencies` from copied manifests (pnpm validates workspace
   devDependencies even under `--prod`) and removes the ten patch entries not
   used by the trimmed dependency set.
3. Sets the runtime root's dependencies to all workspace closure packages plus
   `zod` (generated `typert.host.js` modules import zod, which upstream keeps
   only in root devDependencies).
4. Runs `pnpm install --prod --no-frozen-lockfile --ignore-scripts`.
5. Copies the already-built loong64 `node-pty/build/Release` from the full
   build tree (node-pty was compiled during the full install with the system
   Node headers) and runs `subprocess-local`'s spawn-helper permission script.
6. Prunes tests, source maps, `.d.ts` and `.tsbuildinfo`. `lib/types/*.js`
   must be kept: generated typert host modules import
   `@deepseek-ai/dsh-typert-protocol/lib/types/remote-info.js`.

The trimmed runtime is ~473 MB uncompressed (`node_modules` ~284 MB).

`pnpm deploy` note: if you do try `pnpm deploy`, pnpm 11 asks for
`forceLegacyDeploy: true`, but it still misses peer workspace packages.

## Desktop (Electron 43.7.7) — built

The rc.4 Desktop port is now built and packaged as an unsigned/experimental
Electron 43.7.7 app. The full recipe, source layout, patch list and deviations
from the rc.3 community port (`acdcGGE/dsh_desktop-loong64`, MIT) are in
[`../desktop/README-0.3.0-rc.4.md`](../desktop/README-0.3.0-rc.4.md), with
results and checksums in
[`../desktop/RELEASE_NOTES-0.3.0-rc.4.md`](../desktop/RELEASE_NOTES-0.3.0-rc.4.md).

Short version:
- Applied `apply-adaption.sh` + `apply-adaption-0.3.sh` + the rc.4 extra patch
  (identical to rc.3 extra patch; applies cleanly), plus the
  `sharp@0.35.5` shared-policy patch for the Desktop runtime patch classifier.
- Used Electron 43.7.7 from `darkyzhou/electron-loong64` (embedded Node
  24.21.0) with loong64 runtime Node 24.22.3 / Python 3.12.15 / pnpm 11.28.5.
- 10/10 build gates passed, `prepare-dsh` and packaged-runtime smoke passed,
  including CLI plugin install/remove and Office WASM DOCX/XLSX/PPTX
  conversions. The tar and deb launch under X11 (Xvfb tested) and print the
  local `dsh web` URL.
- Build host had no sudo: Python wheels, sherpa-onnx 1.13.8 package and
  pty.node came from the public rc.3 community build (matching rc.4 lock
  versions), LibreOffice WASM 0.2.4 came from registry.loongnix.cn, and Debian
  forky compat libraries (libxml2.so.2 / libopenblas.so.0 / libgfortran.so.5)
  were downloaded/extracted and bundled in `compat-libs`.
- Still unsigned with placeholder update origin; Electron 44.11.5 was not
  possible on loong64.
