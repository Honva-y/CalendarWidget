#!/bin/bash
# 重新生成 Resources/AppIcon.icns：
#   ./tools/make-icns.sh                  # 从 Resources/AppIcon.iconset 打包（若缺失则从 Resources/AppIcon-1024.png 生成）
#   ./tools/make-icns.sh path/to/icon.png # 从指定 1024×1024 PNG 重建 Resources/AppIcon.iconset 并打包
set -euo pipefail

SRC_ARG=""
if [[ $# -ge 1 ]]; then
    if [[ "$1" = /* ]]; then
        SRC_ARG="$1"
    else
        SRC_ARG="$(pwd)/$1"
    fi
fi

cd "$(dirname "$0")/.."
mkdir -p Resources
SET="Resources/AppIcon.iconset"

if [[ -n "$SRC_ARG" || ! -d "$SET" ]]; then
    SRC="${SRC_ARG:-Resources/AppIcon-1024.png}"
    if [[ ! -f "$SRC" ]]; then
        echo "找不到源图标文件：$SRC" >&2
        exit 1
    fi
    rm -rf "$SET"
    mkdir -p "$SET"
    for s in 16 32 128 256 512; do
        sips -z $s $s "$SRC" --out "$SET/icon_${s}x${s}.png" >/dev/null
        sips -z $((s * 2)) $((s * 2)) "$SRC" --out "$SET/icon_${s}x${s}@2x.png" >/dev/null
    done
fi

iconutil -c icns "$SET" -o Resources/AppIcon.icns
echo "已生成 Resources/AppIcon.icns"
