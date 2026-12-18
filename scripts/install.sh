#!/usr/bin/env bash
# ============================================================
# 通过 ADB 安装修改版 APK 到真机
# 设备默认：192.168.5.104:5555（REDMAGIC NX809J）
# 注意：
#   - Git Bash 下必须 export MSYS_NO_PATHCONV=1，否则 /data/... 路径被误转换
#   - 修改版为 debug 签名，与官方签名不同，首次安装需先卸载官方版（数据会丢）
#   - 后续覆盖安装（debug 签名一致）无需卸载
# ============================================================
set -euo pipefail

export MSYS_NO_PATHCONV=1
ADB="${ADB:-/c/Users/work/AppData/Local/Android/Sdk/platform-tools/adb.exe}"
DEVICE="${DEVICE:-192.168.5.104:5555}"
APK="${1:-$(cd "$(dirname "$0")/.." && pwd)/apk_analysis/wallpaper-engine-mod-aligned.apk}"
PKG="io.wallpaperengine.weclient"

echo "==> [1/3] 连接设备 $DEVICE"
"$ADB" connect "$DEVICE"
"$ADB" -s "$DEVICE" devices -l

echo "==> [2/3] 检查已装版本"
"$ADB" -s "$DEVICE" shell dumpsys package "$PKG" 2>/dev/null \
  | grep -E "versionName|versionCode|lastUpdateTime" | head -5 || echo "    未安装"

echo "==> [3/3] 安装 $APK"
"$ADB" -s "$DEVICE" install -r "$APK"

echo "==> 安装结果："
"$ADB" -s "$DEVICE" shell dumpsys package "$PKG" 2>/dev/null \
  | grep -E "versionName|lastUpdateTime" | head -3

echo "==> 启动应用"
"$ADB" -s "$DEVICE" shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1
