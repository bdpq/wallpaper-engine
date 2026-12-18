# Wallpaper Engine 安卓版 · 逆向分析与改造记录

本仓库记录了对 **Wallpaper Engine 安卓客户端 v2.9.8**（`io.wallpaperengine.weclient`）的完整分析，以及一项实用改造：在播放列表页右上角新增「应用为动态壁纸」播放按钮。

> ⚠️ **合规声明**：Wallpaper Engine 是商业付费软件。本仓库内容仅用于个人学习、逆向研究与自用改造，**请勿分发修改版 APK**，并遵守原软件的许可协议。作者不对使用后果负责。

## 📋 目录

| 文档 | 内容 |
|------|------|
| [01 - APK 分析报告](docs/01-APK分析报告.md) | 基本信息、签名验证、权限、隐私合规、技术架构 |
| [02 - 播放列表轮动机制](docs/02-播放列表轮动机制.md) | 轮动引擎的代码级分析、模式与触发逻辑 |
| [03 - 改造技术记录](docs/03-改造技术记录.md) | 新增播放按钮的完整改造过程、踩坑与 Bug 修复 |
| [patches/](patches/) | 改造涉及的资源与 smali 补丁 |
| [scripts/](scripts/) | 构建与安装脚本 |

## 🎯 改造功能

在「播放列表」页右上角新增一个 ▶️ 播放按钮（id: `browse_action_apply_playlist`），点击后把当前播放列表应用为系统动态壁纸：

1. 调用 `savePlaylist()` 保存当前播放列表
2. 若动态壁纸**已激活** → 调用 `requestWallpaperReload()` 立即重载引擎，按"模式 + 持续时间"轮播
3. 若**未激活** → 发送 `CHANGE_LIVE_WALLPAPER` 广播拉起系统动态壁纸选择器

## 🔧 关于仓库内容

- 仓库**仅保留文档、补丁与脚本**，不含 APK、DEX、so 库、反编译中间产物与签名密钥（见 `.gitignore`）。
- **修改版 APK** 作为本仓库 [Releases](../../releases) 的附件提供下载。
- 复现构建需自备工具：`apktool`、`debug.keystore`、Android SDK `build-tools`（zipalign / apksigner）。

## 🚀 快速开始

```bash
# 查看分析报告
cat docs/01-APK分析报告.md

# 按改造记录复现（需自备工具与原版 APK）
bash scripts/build.sh

# 通过 ADB 安装修改版
bash scripts/install.sh
```

## 📱 真机环境

- 设备：REDMAGIC NX809J（Android 16 / SDK 36 / 1216×2688）
- ADB 无线：`192.168.5.104:5555`
- 目标应用版本：`io.wallpaperengine.weclient` v2.9.8 (versionCode 5443)

## ⚖️ 授权与许可

本项目为逆向工程学习记录，与原作者及 Wallpaper Engine 官方无关。商标与软件版权归各自所有者所有。
