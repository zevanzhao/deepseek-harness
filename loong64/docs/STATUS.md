# Build status — DeepSeek Harness 0.3.0-rc.4 on loong64

Built on 2026-12-20 on a Loongson 3B6000 (Debian forky/sid, loong64/la64v1.0,
glibc 2.43). Host load was shared with a 27 GB virtual machine; the build was
limited to 4 concurrency and 4 GB Node heap (actual gate concurrency 2,
Node heap 2 GB, pnpm network concurrency 4).

## Versions

| Item | Version / result |
| --- | --- |
| Upstream | `dsh-v0.3.0-rc.4`, commit `22a53e17` |
| Build Node | `/usr/bin/node` v24.24.0 (Debian), `libnode-dev` headers at `/usr/include/node` |
| pnpm | 11.28.5 (standalone tarball) |
| Portable Node (tar archives) | v24.24.0 official unofficial-builds loong64 tarball (self-contained, GLIBC <= 2.38) |
| musl-gcc | `loongarch64-linux-gnu-gcc (Debian 16.2.0-8) 16.2.0` |
| Electron for Desktop | not built (upstream asks 44.11.5; loong64 has 43.7.7) |

## Build results

- `pnpm install --frozen-lockfile --config.engine-strict=false` completed on
  3B6000 (4 network / 2 child concurrency, `npm_config_nodedir=/usr`).
- 8/8 artifact gates passed in 558.54 s:
  native addon, Host Typert, host compiler (271 s), Host bundle, Desktop
  bundle, client compiler (179 s), Client bundle, Web build.
- Full native system build (`pnpm exec tsx native/system/scripts/build.ts`)
  produced:
  - `native/system/packages/linux-loong64/bin/landlock-run` (static musl, 66 KB)
  - `native/system/packages/linux-loong64/bin/glibc/system.node` (69 KB)
  - `native/system/packages/linux-loong64/bin/musl/system.node` (70 KB)
- Trimmed production runtime: 392 workspace packages in the `@deepseek-ai/dsh`
  closure; 495 MB uncompressed after pruning (`node_modules` ~284 MB).

## Runtime verification

| Check | Result |
| --- | --- |
| `dsh --version` | `0.3.0-rc.4` |
| `dsh --help` | prints CLI usage, exit 0 |
| `dsh web --no-open --host 127.0.0.1 --port ...` | prints `http://127.0.0.1:.../?token=...` |
| Token URL | `303 See Other` → sets auth cookie → `/` `200`, 49542-byte HTML |
| Bare `/` unauthenticated | `401` |
| Web JS asset (`dsh-client-modules`) | `200`, 40867 bytes |
| Web plugin combo bundle | `200`, 6916918 bytes |
| `node:sqlite` | `DatabaseSync` is a function |
| `sharp` (attachment-local) | 0.35.5 / libvips 8.18.7; 16x16 red PNG encodes to 103 bytes |
| `koffi` (fs-local) | loads, `load` is a function |
| `node-pty` | spawn `/bin/sh -c 'echo PTY_OK'` outputs `PTY_OK` |
| `node-addon-system` launcher path | resolves to trimmed runtime `.../linux-loong64/bin/landlock-run` |
| `landlock-run --probe` | `landlock: fully enforced` |
| `landlock-run` file type | static ELF LoongArch64 executable |
| flock addon | imports `tryLockExclusive` |
| `@deepseek-ai/node-addon-system-linux-loong64` | resolves from workspace |

## Packaging verification

- Debian package metadata: package `deepseek-harness`, version `0.3.0-rc.4`,
  architecture `loong64`, Depends includes `nodejs (>= 24.22.3)`.
- Deb wrapper `/usr/bin/dsh` invokes `/usr/bin/node` on the installed runtime;
  `/usr/bin/deepseek-harness` is a symlink to `dsh`.
- Tar archives contain `deepseek-harness/node/bin/node` (v24.24.0),
  `runtime/` and `check-deps.sh`; extracted and run without system Node.
- `check-deps.sh` reports OK for the bundled Node and native modules.

## Artifact checksums

Filled after packaging; see `loong64/artifacts/SHA256SUMS` and the Release
notes.

```
8eaf83b3328df3b12218d85112a6586146186c41ac4a0ad4865b7aa01691194f  deepseek-harness_0.3.0-rc.4_loong64.deb
b1176d6a97151272fec033f010a37945035252fc67cda8650e88c5c0719399f5  deepseek-harness-linux-loong64-0.3.0-rc.4.tar.gz
bb5a27e4116a626a2db68e5236c5d8c72f4a844f3f6675e42202100315fe1a8f  deepseek-harness-linux-loong64-0.3.0-rc.4.tar.xz
```

## Desktop investigation

Attempted / evaluated on 3B6000:

1. Official `pnpm --dir apps/desktop exec tsx scripts/package-target.ts --dir --unsigned`
   fails immediately with `desktop package: unsupported build host linux-loong64`
   (upstream `TARGETS` only contains linux-x64, mac-arm64/x64, win-x64).
2. Upstream rc.4 pins Electron 44.11.5. The loong64 Electron community builds
   (`darkyzhou/electron-loong64`) top out at 43.7.7 (Node 24.21.0); official
   Electron 44.x has no loong64 artifact and needs glibc 2.42.
3. `node-addon-native-custom-loader` 0.1.10 has no loong64 prebuilt package;
   upstream `app-boot` disables it on loong64 only via extra source patches
   (using `--expose-internals` in the reference rc.3 port).
4. Desktop additionally needs primary-runtime Node+Python+wheels, a
   LibreOffice engine fallback (WASM on loong64), and sherpa-onnx (a Chatbox
   side build exists at `/data/code/sherpa-onnx-1.13.8`, but the full Desktop
   adaptation is still substantial).
5. Reference community port for rc.3: `acdcGGE/dsh_desktop-loong64`
   (Electron 43.7.7, unsigned, multi-hundred-MB runtime). Porting it to rc.4
   and validating Desktop is outside this CLI/Web delivery timebox.

CLI + Web are fully usable now; Desktop remains a separate port.
