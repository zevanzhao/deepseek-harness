#!/usr/bin/env bash
# =============================================================================
# DeepSeek Harness (LoongArch64) 启动器
#
# 龙芯 (loong64) 环境下 electron 桌面端的两个常见坑:
#   1) ELECTRON_RUN_AS_NODE 可能被外部环境(某些 agent/IDE 环境)误置为 1,
#      导致 electron 二进制退化为纯 Node.js, 直接弹出 Node REPL 而非桌面应用。
#   2) 部分 loong64 chromium 默认选择 Wayland 显示后端却无法连接, 报
#      "Failed to initialize Wayland platform ... Exiting"。
#      显式使用 X11 Ozone 后端即可正常出窗。
#
# 本启动器:
#   - 清除 ELECTRON_RUN_AS_NODE, 确保进入真正的 Electron 模式
#   - 通过 --ozone-platform 显式指定显示后端 (默认 x11, 可用环境变量覆盖)
#   - 其余参数原样转发给底层 electron 二进制
# =============================================================================
set -euo pipefail

# 解析符号链接后再定位安装目录: deb 的 /usr/bin/deepseek-harness 指向
# /opt/deepseek-harness/deepseek-harness, 不能按 /usr/bin 查找 .bin。
SELF="$(readlink -f -- "${BASH_SOURCE[0]}")"
HERE="$(cd "$(dirname -- "$SELF")" && pwd)"

# 底层 electron 二进制 (由 electron-builder 产出, 此处已重命名为 .bin)
BIN="$HERE/deepseek-harness.bin"
if [[ ! -x "$BIN" ]]; then
  # 兼容未重命名的旧布局; 绝不能回退到启动器自身, 否则会无限 exec。
  CANDIDATE="$HERE/deepseek-harness"
  if [[ -x "$CANDIDATE" && "$CANDIDATE" != "$SELF" ]]; then
    BIN="$CANDIDATE"
  else
    echo "deepseek-harness: 找不到 Electron 二进制: $HERE/deepseek-harness.bin" >&2
    exit 1
  fi
fi

# 1) 清除可能让 electron 退化为 node 的环境变量
unset ELECTRON_RUN_AS_NODE

# 2) 显示后端: 默认 x11; 可通过 DSH_DESKTOP_OZONE_PLATFORM 覆盖
OZONE="${DSH_DESKTOP_OZONE_PLATFORM:-x11}"
export ELECTRON_OZONE_PLATFORM_HINT="$OZONE"

# 3) 龙芯 Python 轮子来自 rc.3 社区构建: 需要 libxml2.so.2 / libopenblas.so.0
#    (Debian forky 默认分别提供 libxml2.so.16 与 libblas.so.3)。包内 compat-libs
#    携带兼容库, 使 tar 解压包与 deb 都能直接运行。
COMPAT="$HERE/resources/runtime/primary-runtime/dependencies/compat-libs"
if [ -d "$COMPAT" ]; then
  export LD_LIBRARY_PATH="$COMPAT${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
fi

exec "$BIN" --ozone-platform="$OZONE" "$@"
