DeepSeek Harness 0.3.0-rc.4 for LoongArch64 (loong64)

Native CLI + Web UI build on a Loongson 3B6000 (Debian forky/sid, loong64,
glibc 2.43), based on upstream tag dsh-v0.3.0-rc.4 (22a53e17).

What's included
- dsh CLI (profiles, plugins, config dump, headless/SDK entry points)
- dsh web local Web UI and HTTP/WebSocket backend
- Native system package @deepseek-ai/node-addon-system-linux-loong64:
  static musl landlock-run launcher, glibc + musl flock Node-API addons
- loong64 node-pty build, sharp 0.35.5 + libvips 8.18.7, koffi 3.1.1,
  Node 24 built-in node:sqlite
- LoongArch64 native packages for oxlint, rolldown, lightningcss, lefthook,
  node-addon-require-builtin 0.1.10 and sharp

LoongArch64 changes carried over from the rc.2 port
- .npmrc registries plus pnpm packageExtensions for loong64 optional binaries
- patches/sharp@0.35.5.patch
- native/system/packages/linux-loong64 platform package metadata and entry
  optionalDependency wiring
- regenerated rc.4 pnpm-lock.yaml (the rc.2 lockfile is not reused)
- node-addon-require-builtin aligned to 0.1.10 for rc.4

Assets
- deepseek-harness_0.3.0-rc.4_loong64.deb
- deepseek-harness-linux-loong64-0.3.0-rc.4.tar.gz
- deepseek-harness-linux-loong64-0.3.0-rc.4.tar.xz
- SHA256SUMS

SHA-256
8eaf83b3328df3b12218d85112a6586146186c41ac4a0ad4865b7aa01691194f  deepseek-harness_0.3.0-rc.4_loong64.deb
b1176d6a97151272fec033f010a37945035252fc67cda8650e88c5c0719399f5  deepseek-harness-linux-loong64-0.3.0-rc.4.tar.gz
bb5a27e4116a626a2db68e5236c5d8c72f4a844f3f6675e42202100315fe1a8f  deepseek-harness-linux-loong64-0.3.0-rc.4.tar.xz

Install
  sudo apt install ./deepseek-harness_0.3.0-rc.4_loong64.deb
  dsh --version
  dsh web

or standalone (no system Node.js needed):
  tar -xJf deepseek-harness-linux-loong64-0.3.0-rc.4.tar.xz
  cd deepseek-harness
  ./check-deps.sh
  ./dsh --version
  ./dsh web

The deb depends on nodejs (>= 24.22.3), ca-certificates, libc6, libstdc++6
and libgcc-s1; apt resolves those automatically. The tar archives embed a
portable Node.js 24.24.0 (official unofficial-builds loong64 tarball) and therefore do not
need the system nodejs package; only glibc >= 2.42 and the standard
libstdc++/libgcc runtime. Both include DEPENDENCIES.md and INSTALL.md; the tar
also includes check-deps.sh.

Verified
- pnpm install + 8/8 build gates passed (~9 min on 3B6000, within the
  4-concurrency/4GB-heap limit; build gates ran at concurrency 2)
- dsh --version -> 0.3.0-rc.4; dsh --help works
- dsh web: token URL -> 303 login redirect -> / 200 (49542-byte HTML);
  JS asset 200 (40867 bytes), plugin combo bundle 200 (6916918 bytes)
- node-pty spawn command -> PTY_OK
- sharp PNG encode -> 103-byte PNG
- native/system landlock-run --probe -> landlock: fully enforced
- node:sqlite DatabaseSync and koffi load
- tar archive extracted with bundled Node 24.24.0: check-deps.sh OK, dsh web 200
- deb metadata and contents checked with dpkg-deb -I / -c

Desktop (Electron 43.7.7, unsigned/experimental)
- Built separately after the CLI/Web delivery using Electron 43.7.7 loong64
  (darkyzhou/electron-loong64, embedded Node 24.21.0) and the MIT-licensed
  rc.3 adaptation recipe acdcGGE/dsh_desktop-loong64 adapted to rc.4.
- Artifacts:
  - deepseek-harness_0.3.0.rc.4-1_loong64.deb
  - deepseek-harness-0.3.0-rc.4-linux-loong64.tar.gz
  - deepseek-harness-0.3.0-rc.4-linux-loong64.tar.xz
  - deepseek-harness.desktop, install.sh, SHA256SUMS
- SHA-256:
  49ed169686640a5f9ee2a17bfc88815186f9424c10de94bb0af2cf4352ffc35a  deepseek-harness_0.3.0.rc.4-1_loong64.deb
  b9a9658ed2ad4949ebbbe1e5767b681e27f97124a6533107d7bba39a8cd66599  deepseek-harness-0.3.0-rc.4-linux-loong64.tar.gz
  3a84f9dfb5f546fcb31de021c2ed6ffba3b4f953ff65a8c6bab84554f53a8ab8  deepseek-harness-0.3.0-rc.4-linux-loong64.tar.xz
  37557123e839fe7099495f4738dcac66478a2fcc5c555ca698f32632f56c43eb  deepseek-harness.desktop
  40e2bf471e8730f62fa3731ef3789f16a35de36beb97a119bbef8c72e772a816  install.sh
- Verified: 10/10 build gates, prepare-dsh + packaged-runtime smoke, Office
  WASM DOCX/XLSX/PPTX round trips, CLI plugin install/remove, standalone tar
  launch with Electron 43.7.7 (prints dsh web URL). See
  loong64/desktop/RELEASE_NOTES-0.3.0-rc.4.md for details and caveats
  (unsigned, reused rc.3-built wheels/sherpa/pty, bundled compat libs).

Notes
- Do not use upstream auto-updaters with this build; there is no loong64
  release feed.
- The tar archives bundle the official Node unofficial-builds v24.24.0 loong64
  tarball (self-contained, max GLIBC_2.38). node-pty requires GLIBC_2.42, so
  the full package needs new-world glibc >= 2.42.
- pnpm 11.28.5's pnpm deploy omits workspace peer packages; the runtime tree
  is assembled with a workspace closure + pnpm install --prod instead.

Source, patches and build docs:
https://github.com/zevanzhao/deepseek-harness/tree/loong64-dsh-v0.3.0-rc.4
