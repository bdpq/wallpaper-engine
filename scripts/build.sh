#!/usr/bin/env bash
# ============================================================
# 从原版 wallpaper-engine.apk 重建修改版（新增播放列表应用按钮）
# 前置依赖：
#   - apktool.jar（建议 2.9.3+，本项目验证版本）
#   - debug.keystore（签名密钥，alias=androiddebugkey, pass=android）
#   - Android SDK build-tools（提供 zipalign / apksigner）
#   - 原版 wallpaper-engine.apk
# 注意：本脚本仅演示流程，补丁需按 docs/03 + patches/ 手工应用后再执行回编译。
# ============================================================
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APKTOOL="${APKTOOL:-$ROOT/apktool.jar}"
KEYSTORE="${KEYSTORE:-$ROOT/debug.keystore}"
BUILD_TOOLS="${BUILD_TOOLS:-/c/Users/work/AppData/Local/Android/Sdk/build-tools/36.0.0}"
SRC_APK="$ROOT/wallpaper-engine.apk"
MOD_DIR="$ROOT/apk_analysis/mod"
OUT_DIR="$ROOT/apk_analysis"

echo "==> [1/4] 解包原版 APK（含 smali）"
java -jar "$APKTOOL" decode "$SRC_APK" -o "$MOD_DIR" -f

echo "==> [2/4] 应用补丁"
echo "    请按 patches/ 与 docs/03-改造技术记录.md 手工应用以下改动："
echo "      - res/menu/menu_playlist.xml 加播放按钮"
echo "      - ids.xml / public.xml / R\$id.smali 加 id 0x7f090291"
echo "      - BrowseActivity.smali 注入 onOptionsItemSelected 分支（if-eq！）"
echo "      - 处理 android:defaultLocale 兼容问题"
read -r -p "    补丁应用完成后按回车继续..." _

echo "==> [3/4] 回编译 + 对齐"
java -jar "$APKTOOL" build "$MOD_DIR" -o "$OUT_DIR/unsigned.apk"
"$BUILD_TOOLS/zipalign.exe" -f -p 4 "$OUT_DIR/unsigned.apk" "$OUT_DIR/aligned.apk"

echo "==> [4/4] 签名"
"$BUILD_TOOLS/apksigner.bat" sign \
  --ks "$KEYSTORE" --ks-key-alias androiddebugkey \
  --ks-pass pass:android --key-pass pass:android \
  "$OUT_DIR/aligned.apk"
"$BUILD_TOOLS/apksigner.bat" verify "$OUT_DIR/aligned.apk"

echo "==> 完成：$OUT_DIR/aligned.apk"
echo "    用 scripts/install.sh 安装到设备"
