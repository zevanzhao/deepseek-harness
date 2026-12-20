DeepSeek Harness Desktop 0.3.0-rc.4 for LoongArch64 (loong64) — unsigned/experimental

Built from upstream `dsh-v0.3.0-rc.4` (22a53e17) on a Loongson 3B6000
(Debian forky/sid, loong64, glibc 2.43), with Electron 43.7.7 from
darkyzhou/electron-loong64 (embedded Node 24.21.0).

What works / verified
- Electron 43.7.7 launches the packaged app from the standalone tar.gz/tar.xz
  under X11; `dsh web: http://127.0.0.1:43677/?token=...` is printed and
  renderer/utility/GPU child processes start.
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
- deb metadata: Version 0.3.0.rc.4-1, Architecture loong64,
  Installed-Size 1592448 KB, Depends includes electron runtime libs, Python
  wheel libs, libopenblas0-pthread and libxml2. Unsigned build.

Artifacts
- deepseek-harness_0.3.0.rc.4-1_loong64.deb (387 MB)
- deepseek-harness-0.3.0-rc.4-linux-loong64.tar.gz (434 MB)
- deepseek-harness-0.3.0-rc.4-linux-loong64.tar.xz (279 MB)
- deepseek-harness.desktop
- install.sh (tar installer/uninstaller; default /opt/deepseek-harness or --user)
- SHA256SUMS

SHA-256
49ed169686640a5f9ee2a17bfc88815186f9424c10de94bb0af2cf4352ffc35a  deepseek-harness_0.3.0.rc.4-1_loong64.deb
b9a9658ed2ad4949ebbbe1e5767b681e27f97124a6533107d7bba39a8cd66599  deepseek-harness-0.3.0-rc.4-linux-loong64.tar.gz
3a84f9dfb5f546fcb31de021c2ed6ffba3b4f953ff65a8c6bab84554f53a8ab8  deepseek-harness-0.3.0-rc.4-linux-loong64.tar.xz
37557123e839fe7099495f4738dcac66478a2fcc5c555ca698f32632f56c43eb  deepseek-harness.desktop
40e2bf471e8730f62fa3731ef3789f16a35de36beb97a119bbef8c72e772a816  install.sh

Install
- Debian/Deepin/UOS (apt resolves Depends):
    sudo apt install ./deepseek-harness_0.3.0.rc.4-1_loong64.deb
	/usr/bin/deepseek-harness
- Standalone tar (contains compat libs in
  resources/runtime/primary-runtime/dependencies/compat-libs):
    tar -xJf deepseek-harness-0.3.0-rc.4-linux-loong64.tar.xz
    cd deepseek-harness-0.3.0-rc.4-linux-loong64
    ./deepseek-harness
  or ./install.sh (system) / ./install.sh --user; desktop entry included as
  deepseek-harness.desktop.

Provenance / caveats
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
