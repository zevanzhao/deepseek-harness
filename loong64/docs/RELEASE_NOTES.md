# DeepSeek Harness 0.3.0-rc.4 龙芯 LoongArch64（loong64）发布说明

在龙芯 3B6000（Debian forky/sid，loong64，glibc 2.43）上构建的原生 CLI + Web UI 版本，基于上游标签 `dsh-v0.3.0-rc.4`（`22a53e17`）。

## 包含内容

- `dsh` CLI（profile、插件、配置导出、无头/SDK 入口）
- `dsh web` 本地 Web UI 与 HTTP/WebSocket 后端
- 原生系统包 `@deepseek-ai/node-addon-system-linux-loong64`：静态 musl `landlock-run` 启动器，glibc + musl `flock` Node-API 插件
- loong64 版 `node-pty` 构建、`sharp 0.35.5` + `libvips 8.18.7`、`koffi 3.1.1`、Node 24 内置 `node:sqlite`
- `oxlint`、`rolldown`、`lightningcss`、`lefthook`、`node-addon-require-builtin 0.1.10` 和 `sharp` 的 LoongArch64 原生包

## 从 rc.2 移植沿用的 LoongArch64 改动

- `.npmrc` 仓库配置，以及针对 loong64 可选二进制的 pnpm `packageExtensions`
- `patches/sharp@0.35.5.patch`
- `native/system/packages/linux-loong64` 平台包元数据和入口 `optionalDependency` 接线
- 重新生成的 rc.4 `pnpm-lock.yaml`（不复用 rc.2 的锁文件）
- `node-addon-require-builtin` 对齐到 rc.4 使用的 `0.1.10`

## 产物

- `deepseek-harness_0.3.0-rc.4_loong64.deb`
- `deepseek-harness-linux-loong64-0.3.0-rc.4.tar.gz`
- `deepseek-harness-linux-loong64-0.3.0-rc.4.tar.xz`
- `SHA256SUMS`

## SHA-256

```text
8eaf83b3328df3b12218d85112a6586146186c41ac4a0ad4865b7aa01691194f  deepseek-harness_0.3.0-rc.4_loong64.deb
b1176d6a97151272fec033f010a37945035252fc67cda8650e88c5c0719399f5  deepseek-harness-linux-loong64-0.3.0-rc.4.tar.gz
bb5a27e4116a626a2db68e5236c5d8c72f4a844f3f6675e42202100315fe1a8f  deepseek-harness-linux-loong64-0.3.0-rc.4.tar.xz
```

## 安装

```sh
sudo apt install ./deepseek-harness_0.3.0-rc.4_loong64.deb
dsh --version
dsh web
```

或使用独立包（无需系统 Node.js）：

```sh
tar -xJf deepseek-harness-linux-loong64-0.3.0-rc.4.tar.xz
cd deepseek-harness
./check-deps.sh
./dsh --version
./dsh web
```

deb 依赖 `nodejs (>= 24.22.3)`、`ca-certificates`、`libc6`、`libstdc++6` 和 `libgcc-s1`；apt 会自动解析这些依赖。tar 包内嵌便携版 Node.js 24.24.0（官方 unofficial-builds loong64 压缩包），因此不需要系统 `nodejs` 包；只需要 glibc >= 2.42 以及标准 `libstdc++`/`libgcc` 运行时。两者都包含 `DEPENDENCIES.md` 和 `INSTALL.md`；tar 包还包含 `check-deps.sh`。

## 已验证

- `pnpm install` + 8/8 构建门禁通过（3B6000 上约 9 分钟，满足 4 并发/4GB 堆限制；构建门禁以并发 2 运行）
- `dsh --version` -> `0.3.0-rc.4`；`dsh --help` 正常
- `dsh web`：token URL -> 303 登录重定向 -> `/` 返回 200（49542 字节 HTML）；JS 资源返回 200（40867 字节），插件组合包返回 200（6916918 字节）
- `node-pty` 执行 spawn 命令 -> `PTY_OK`
- `sharp` PNG 编码 -> 103 字节 PNG
- `native/system` 运行 `landlock-run --probe` -> `landlock: fully enforced`
- `node:sqlite` `DatabaseSync` 和 `koffi` 加载成功
- 使用内置 Node 24.24.0 解压 tar 包：`check-deps.sh` 通过，`dsh web` 返回 200
- 使用 `dpkg-deb -I / -c` 检查 deb 元数据和内容

## Desktop（Electron 43.7.7，未签名/实验性）

- 在 CLI/Web 交付之后单独构建，使用 Electron 43.7.7 loong64（darkyzhou/electron-loong64，内置 Node 24.21.0），以及适配到 rc.4 的 MIT 许可 rc.3 适配配方 acdcGGE/dsh_desktop-loong64。
- 产物：
  - `deepseek-harness_0.3.0.rc.4-3_loong64.deb`
  - `deepseek-harness-0.3.0-rc.4-linux-loong64.tar.gz`
  - `deepseek-harness-0.3.0-rc.4-linux-loong64.tar.xz`
  - `deepseek-harness.desktop`、`install.sh`、`SHA256SUMS`
- SHA-256：
  ```text
  97edcbd01f18acbd29f0e4724576855f9a238e2db219fa94c2898081dfaa1064  deepseek-harness_0.3.0.rc.4-3_loong64.deb
  63c1b9e8bfc4e8827623169d6f03e0cc05581021e9f689b78e1d212af4ac0971  deepseek-harness-0.3.0-rc.4-linux-loong64.tar.gz
  a860f27324a2861668296ecb33967651ad44aed54e335d2cf144170c80bbea40  deepseek-harness-0.3.0-rc.4-linux-loong64.tar.xz
  37557123e839fe7099495f4738dcac66478a2fcc5c555ca698f32632f56c43eb  deepseek-harness.desktop
  40e2bf471e8730f62fa3731ef3789f16a35de36beb97a119bbef8c72e772a816  install.sh
  ```
- 已验证：10/10 构建门禁、prepare-dsh + 打包运行时冒烟测试、Office WASM DOCX/XLSX/PPTX 往返转换、CLI 插件安装/卸载、使用 Electron 43.7.7 启动独立 tar 包（打印 dsh web URL）。详情和注意事项（未签名、复用 rc.3 构建的 wheels/sherpa/pty、内置 compat 库）见 `loong64/desktop/RELEASE_NOTES-0.3.0-rc.4.md`。
- 修复 `/usr/bin/deepseek-harness` 符号链接启动器的递归 exec 问题，并重新打包 deb（`0.3.0.rc.4-2`）及 tar.gz/tar.xz。
- deb 依赖已从旧 ABI 的 `libxml2` 改为 forky 常规源提供的 `libxml2-16`；`libxml2.so.2` 继续由包内 `compat-libs` 提供，安装不再需要 snapshot 源中的旧 `libxml2` 包。

## 说明

- 请勿对此构建使用上游自动更新器；目前没有 loong64 发布源。
- tar 包打包了官方 Node unofficial-builds v24.24.0 loong64 压缩包（自包含，最高需要 GLIBC_2.38）。`node-pty` 需要 GLIBC_2.42，因此完整包需要新世界 glibc >= 2.42。
- pnpm 11.28.5 的 `pnpm deploy` 会遗漏 workspace peer 包；运行时树通过 workspace closure + `pnpm install --prod` 组装。

源码、补丁和构建文档：
https://github.com/zevanzhao/deepseek-harness/tree/loong64-dsh-v0.3.0-rc.4

---

# DeepSeek Harness 0.3.0-rc.4 for LoongArch64 (loong64)

Native CLI + Web UI build on a Loongson 3B6000 (Debian forky/sid, loong64,
glibc 2.43), based on upstream tag dsh-v0.3.0-rc.4 (22a53e17).

## What's included

- dsh CLI (profiles, plugins, config dump, headless/SDK entry points)
- dsh web local Web UI and HTTP/WebSocket backend
- Native system package @deepseek-ai/node-addon-system-linux-loong64:
  static musl landlock-run launcher, glibc + musl flock Node-API addons
- loong64 node-pty build, sharp 0.35.5 + libvips 8.18.7, koffi 3.1.1,
  Node 24 built-in node:sqlite
- LoongArch64 native packages for oxlint, rolldown, lightningcss, lefthook,
  node-addon-require-builtin 0.1.10 and sharp

## LoongArch64 changes carried over from the rc.2 port

- .npmrc registries plus pnpm packageExtensions for loong64 optional binaries
- patches/sharp@0.35.5.patch
- native/system/packages/linux-loong64 platform package metadata and entry
  optionalDependency wiring
- regenerated rc.4 pnpm-lock.yaml (the rc.2 lockfile is not reused)
- node-addon-require-builtin aligned to 0.1.10 for rc.4

## Assets

- deepseek-harness_0.3.0-rc.4_loong64.deb
- deepseek-harness-linux-loong64-0.3.0-rc.4.tar.gz
- deepseek-harness-linux-loong64-0.3.0-rc.4.tar.xz
- SHA256SUMS

## SHA-256

```text
8eaf83b3328df3b12218d85112a6586146186c41ac4a0ad4865b7aa01691194f  deepseek-harness_0.3.0-rc.4_loong64.deb
b1176d6a97151272fec033f010a37945035252fc67cda8650e88c5c0719399f5  deepseek-harness-linux-loong64-0.3.0-rc.4.tar.gz
bb5a27e4116a626a2db68e5236c5d8c72f4a844f3f6675e42202100315fe1a8f  deepseek-harness-linux-loong64-0.3.0-rc.4.tar.xz
```

## Install

```sh
sudo apt install ./deepseek-harness_0.3.0-rc.4_loong64.deb
dsh --version
dsh web
```

or standalone (no system Node.js needed):

```sh
tar -xJf deepseek-harness-linux-loong64-0.3.0-rc.4.tar.xz
cd deepseek-harness
./check-deps.sh
./dsh --version
./dsh web
```

The deb depends on nodejs (>= 24.22.3), ca-certificates, libc6, libstdc++6
and libgcc-s1; apt resolves those automatically. The tar archives embed a
portable Node.js 24.24.0 (official unofficial-builds loong64 tarball) and therefore do not
need the system nodejs package; only glibc >= 2.42 and the standard
libstdc++/libgcc runtime. Both include DEPENDENCIES.md and INSTALL.md; the tar
also includes check-deps.sh.

## Verified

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

## Desktop (Electron 43.7.7, unsigned/experimental)

- Built separately after the CLI/Web delivery using Electron 43.7.7 loong64
  (darkyzhou/electron-loong64, embedded Node 24.21.0) and the MIT-licensed
  rc.3 adaptation recipe acdcGGE/dsh_desktop-loong64 adapted to rc.4.
- Artifacts:
  - deepseek-harness_0.3.0.rc.4-3_loong64.deb
  - deepseek-harness-0.3.0-rc.4-linux-loong64.tar.gz
  - deepseek-harness-0.3.0-rc.4-linux-loong64.tar.xz
  - deepseek-harness.desktop, install.sh, SHA256SUMS
- SHA-256:
  97edcbd01f18acbd29f0e4724576855f9a238e2db219fa94c2898081dfaa1064  deepseek-harness_0.3.0.rc.4-3_loong64.deb
  63c1b9e8bfc4e8827623169d6f03e0cc05581021e9f689b78e1d212af4ac0971  deepseek-harness-0.3.0-rc.4-linux-loong64.tar.gz
  a860f27324a2861668296ecb33967651ad44aed54e335d2cf144170c80bbea40  deepseek-harness-0.3.0-rc.4-linux-loong64.tar.xz
  37557123e839fe7099495f4738dcac66478a2fcc5c555ca698f32632f56c43eb  deepseek-harness.desktop
  40e2bf471e8730f62fa3731ef3789f16a35de36beb97a119bbef8c72e772a816  install.sh
- Verified: 10/10 build gates, prepare-dsh + packaged-runtime smoke, Office
  WASM DOCX/XLSX/PPTX round trips, CLI plugin install/remove, standalone tar
  launch with Electron 43.7.7 (prints dsh web URL). See
  loong64/desktop/RELEASE_NOTES-0.3.0-rc.4.md for details and caveats
  (unsigned, reused rc.3-built wheels/sherpa/pty, bundled compat libs).
- Fixed the `/usr/bin/deepseek-harness` symlink launcher recursive-exec bug and
  rebuilt the deb (`0.3.0.rc.4-2`) plus tar.gz/tar.xz.
- Changed the deb dependency from the old-ABI `libxml2` package to `libxml2-16` from the regular forky repository; `libxml2.so.2` remains bundled in `compat-libs`, so installing no longer needs the old `libxml2` package from the snapshot repository.

## Notes

- Do not use upstream auto-updaters with this build; there is no loong64
  release feed.
- The tar archives bundle the official Node unofficial-builds v24.24.0 loong64
  tarball (self-contained, max GLIBC_2.38). node-pty requires GLIBC_2.42, so
  the full package needs new-world glibc >= 2.42.
- pnpm 11.28.5's pnpm deploy omits workspace peer packages; the runtime tree
  is assembled with a workspace closure + pnpm install --prod instead.

Source, patches and build docs:
https://github.com/zevanzhao/deepseek-harness/tree/loong64-dsh-v0.3.0-rc.4
