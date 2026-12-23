# DeepSeek Harness Desktop 0.3.0-rc.4 龙芯 LoongArch64（loong64）发布说明 — 未签名/实验性版本

在龙芯 3B6000（Debian forky/sid，loong64，glibc 2.43）上，基于上游 `dsh-v0.3.0-rc.4`（`22a53e17`）构建，使用 darkyzhou/electron-loong64 的 Electron 43.7.7（内置 Node 24.21.0）。

## 可用/已验证功能

- Electron 43.7.7 可在 X11 下从独立 tar.gz/tar.xz 启动打包后的应用；会打印 `dsh web: http://127.0.0.1:43677/?token=...`，且 renderer/utility/GPU 子进程正常启动。
- deb 的 `/usr/bin/deepseek-harness` 符号链接启动问题已修复：启动器先解析符号链接再定位 `/opt/deepseek-harness/deepseek-harness.bin`，不再回退到自身导致递归 exec；已验证经符号链接启动可在 X11 下出现 “DeepSeek Harness” 窗口（首次启动约 8–10 秒）。
- deb 依赖已从旧 ABI 的 `libxml2` 改为 forky 常规源提供的 `libxml2-16`；`libxml2.so.2` 继续由包内 `compat-libs` 提供，安装不再需要 snapshot 源中的旧 `libxml2` 包。
- 打包运行时冒烟测试通过：
  - node 24.21.0，platform linux，arch loong64
  - koffi、sharp、HTML 渲染、pty、pnpm、内置 ripgrep、glob 全部为 true
  - CLI 离线插件安装和卸载通过
  - 打包的 Office 技能加载成功
  - DOCX、XLSX、PPTX -> PDF、图像渲染、转换和重新计算通过（LibreOffice WASM 引擎）
- 构建门禁：10/10 通过（287.98 秒）。
- Desktop 运行时：Node 24.22.3、Python 3.12.15（numpy 2.3.5、pandas 3.0.1、Pillow 12.3.0、lxml 6.1.3）、pnpm 11.28.5、LibreOffice WASM 0.2.4、sherpa-onnx 1.13.8、loong64 node-pty 和 system.node/landlock-run。
- deb 元数据：Version `0.3.0.rc.4-3`，Architecture `loong64`，Installed-Size 1592448 KB，Depends 包含 electron 运行时库、Python wheel 库、libopenblas0-pthread 和 libxml2-16。未签名构建。

## 产物

- `deepseek-harness_0.3.0.rc.4-3_loong64.deb`（387 MB）
- `deepseek-harness-0.3.0-rc.4-linux-loong64.tar.gz`（434 MB）
- `deepseek-harness-0.3.0-rc.4-linux-loong64.tar.xz`（279 MB）
- `deepseek-harness.desktop`
- `install.sh`（tar 安装/卸载脚本；默认安装到 `/opt/deepseek-harness`，或使用 `--user`）
- `SHA256SUMS`

## SHA-256

```text
97edcbd01f18acbd29f0e4724576855f9a238e2db219fa94c2898081dfaa1064  deepseek-harness_0.3.0.rc.4-3_loong64.deb
63c1b9e8bfc4e8827623169d6f03e0cc05581021e9f689b78e1d212af4ac0971  deepseek-harness-0.3.0-rc.4-linux-loong64.tar.gz
a860f27324a2861668296ecb33967651ad44aed54e335d2cf144170c80bbea40  deepseek-harness-0.3.0-rc.4-linux-loong64.tar.xz
37557123e839fe7099495f4738dcac66478a2fcc5c555ca698f32632f56c43eb  deepseek-harness.desktop
40e2bf471e8730f62fa3731ef3789f16a35de36beb97a119bbef8c72e772a816  install.sh
```

## 安装

- Debian/Deepin/UOS（apt 解析 Depends）：
    ```sh
    sudo apt install ./deepseek-harness_0.3.0.rc.4-3_loong64.deb
    /usr/bin/deepseek-harness
    ```
- 独立 tar 包（包含 compat 库，位于 `resources/runtime/primary-runtime/dependencies/compat-libs`）：
    ```sh
    tar -xJf deepseek-harness-0.3.0-rc.4-linux-loong64.tar.xz
    cd deepseek-harness-0.3.0-rc.4-linux-loong64
    ./deepseek-harness
    ```
  或使用 `./install.sh`（系统安装）/ `./install.sh --user`；桌面入口包含为 `deepseek-harness.desktop`。

## 来源/注意事项

- Electron 43.7.7 loong64（darkyzhou/electron-loong64）替代上游的 Electron 44.11.5，因为后者没有 loong64 构建。
- `node-addon-native-custom-loader` 没有 loong64 包；采用 rc.2/rc.3 社区方案（将 classify 0.1.10 视为 shared，并使用 `--expose-internals` 加载 Node 内部模块）。来自 acdcGGE/dsh_desktop-loong64（MIT）的参考适配脚本和补丁包含在 `loong64/desktop/` 下。
- 构建主机限制（无 sudo）：4 个 Python wheels（numpy/pandas/Pillow/lxml）以及 sherpa-onnx 1.13.8 包 + pty.node 复用了公开的 rc.3 社区构建产物，LibreOffice WASM 包从 registry.loongnix.cn 获取，Debian forky 兼容库（libxml2.so.2 / libopenblas.so.0 / libgfortran.so.5）从 Debian 包中提取并打包到 compat-libs 中。它们在本机通过了所有冒烟测试。
- 未签名构建，update origin 为占位值（无自动更新）。不随包提供音频/语音模型（仅包含 sherpa-onnx 运行时）。测试 Xvfb 显示上的 GPU 日志显示 `Failed to initialize cpuinfo` 和一次瞬态 GPU command buffer 警告；UI 仍能启动。在龙芯 7A2000/loonggpu-dc 桌面上，请使用相同的 X11 ozone/启动器；如果窗口空白，可考虑软件渲染（在该硬件上 Chatbox 需要这一变通方案）。
- 源码、适配脚本和构建文档：
  https://github.com/zevanzhao/deepseek-harness/tree/loong64-dsh-v0.3.0-rc.4-desktop

---

# DeepSeek Harness Desktop 0.3.0-rc.4 for LoongArch64 (loong64) — unsigned/experimental

Built from upstream `dsh-v0.3.0-rc.4` (22a53e17) on a Loongson 3B6000
(Debian forky/sid, loong64, glibc 2.43), with Electron 43.7.7 from
darkyzhou/electron-loong64 (embedded Node 24.21.0).

## What works / verified

- Electron 43.7.7 launches the packaged app from the standalone tar.gz/tar.xz
  under X11; `dsh web: http://127.0.0.1:43677/?token=...` is printed and
  renderer/utility/GPU child processes start.
- Fixed the deb `/usr/bin/deepseek-harness` symlink launcher bug: the launcher now resolves the symlink before locating `/opt/deepseek-harness/deepseek-harness.bin` and no longer falls back to itself in a recursive exec loop; verified that launching through the symlink opens the "DeepSeek Harness" window under X11 (~8–10 s on first start).
- Changed the deb dependency from the old-ABI `libxml2` package to `libxml2-16` from the regular forky repository; `libxml2.so.2` remains bundled in `compat-libs`, so installing no longer needs the old `libxml2` package from the snapshot repository.
- Packaged runtime smoke passed:
  - node 24.21.0, platform linux, arch loong64
  - koffi, sharp, html rendering, pty, pnpm, bundled ripgrep, glob all true
  - CLI offline plugin installation and removal passed
  - packaged Office skills loaded
  - DOCX, XLSX, PPTX -> PDF, image rendering, conversion and recalculation
    passed (LibreOffice WASM engine)
- Build gates: 10/10 passed (287.98 s).
- Desktop runtime: Node 24.22.3, Python 3.12.15 (numpy 2.3.5, pandas 3.0.1,
  Pillow 12.3.0, lxml 6.1.3), pnpm 11.28.5, LibreOffice WASM 0.2.4,
  sherpa-onnx 1.13.8, loong64 node-pty and system.node/landlock-run.
- deb metadata: Version 0.3.0.rc.4-3, Architecture loong64,
  Installed-Size 1592448 KB, Depends includes electron runtime libs, Python
  wheel libs, libopenblas0-pthread and libxml2-16. Unsigned build.

## Artifacts

- deepseek-harness_0.3.0.rc.4-3_loong64.deb (387 MB)
- deepseek-harness-0.3.0-rc.4-linux-loong64.tar.gz (434 MB)
- deepseek-harness-0.3.0-rc.4-linux-loong64.tar.xz (279 MB)
- deepseek-harness.desktop
- install.sh (tar installer/uninstaller; default /opt/deepseek-harness or --user)
- SHA256SUMS

## SHA-256

```text
97edcbd01f18acbd29f0e4724576855f9a238e2db219fa94c2898081dfaa1064  deepseek-harness_0.3.0.rc.4-3_loong64.deb
63c1b9e8bfc4e8827623169d6f03e0cc05581021e9f689b78e1d212af4ac0971  deepseek-harness-0.3.0-rc.4-linux-loong64.tar.gz
a860f27324a2861668296ecb33967651ad44aed54e335d2cf144170c80bbea40  deepseek-harness-0.3.0-rc.4-linux-loong64.tar.xz
37557123e839fe7099495f4738dcac66478a2fcc5c555ca698f32632f56c43eb  deepseek-harness.desktop
40e2bf471e8730f62fa3731ef3789f16a35de36beb97a119bbef8c72e772a816  install.sh
```

## Install

- Debian/Deepin/UOS (apt resolves Depends):
    ```sh
    sudo apt install ./deepseek-harness_0.3.0.rc.4-3_loong64.deb
    /usr/bin/deepseek-harness
    ```
- Standalone tar (contains compat libs in
  resources/runtime/primary-runtime/dependencies/compat-libs):
    ```sh
    tar -xJf deepseek-harness-0.3.0-rc.4-linux-loong64.tar.xz
    cd deepseek-harness-0.3.0-rc.4-linux-loong64
    ./deepseek-harness
    ```
  or ./install.sh (system) / ./install.sh --user; desktop entry included as
  deepseek-harness.desktop.

## Provenance / caveats

- Electron 43.7.7 loong64 (darkyzhou/electron-loong64) substitutes upstream's
  Electron 44.11.5, which has no loong64 build.
- `node-addon-native-custom-loader` has no loong64 package; the rc.2/rc.3
  community approach (classify 0.1.10 as shared and load Node internals with
  --expose-internals) is used. The reference adaptation scripts and patches from
  acdcGGE/dsh_desktop-loong64 (MIT) are included under loong64/desktop/.
- Build-host limitations (no sudo): the 4 Python wheels (numpy/pandas/Pillow/lxml)
  and the sherpa-onnx 1.13.8 package + pty.node were reused from the public
  rc.3 community build, the LibreOffice WASM package was fetched from
  registry.loongnix.cn, and Debian forky compat libs (libxml2.so.2 /
  libopenblas.so.0 / libgfortran.so.5) were extracted from Debian packages and
  bundled in compat-libs. They passed all smoke tests on this host.
- Unsigned build with placeholder update origin (no auto-updates). Audio/voice
  models are not shipped (sherpa-onnx runtime only). GPU logs on the test Xvfb
  display showed `Failed to initialize cpuinfo` and a transient GPU command
  buffer warning; UI still launched. On Loongson 7A2000/loonggpu-dc desktops,
  use the same X11 ozone/launcher and consider software rendering if the
  window is blank (Chatbox needed that workaround on this hardware).
- Source, adaptation scripts and build docs:
  https://github.com/zevanzhao/deepseek-harness/tree/loong64-dsh-v0.3.0-rc.4-desktop
