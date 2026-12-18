# 01 · APK 分析报告

分析对象：`wallpaper-engine.apk`（155 MB，1961 个条目，解压后 190 MB）

## 1. 基本信息

| 项目 | 内容 |
|------|------|
| 应用名称 | Wallpaper Engine 壁纸引擎 |
| 包名 | `io.wallpaperengine.weclient` |
| 版本 | v2.9.8（versionCode 5443） |
| 文件大小 | 155 MB（解压后 190 MB） |
| 支持系统 | Android 10（SDK 29）起，目标 SDK 37 |
| 构建工具 | Android Gradle Plugin 9.5.2 |
| SHA256 | `e6e2574946800abddf1cca3a7945f3af0a5e6c7a6860dac844466b6b3c028d9e` |

## 2. 签名与来源 ✅

- **签名者**：`CN=Kristjan Skutta, L=Berlin` —— Wallpaper Engine 原作者本人，证书有效期至 2046 年，SHA256withRSA / 2048 位。
- **中国区分发**：青岛青橙创新信息科技有限公司，客服邮箱 support@wallpaperengine.io。
- **结论**：官方正版，非第三方重打包。

## 3. 权限分析（15 项，均有对应功能）

| 类别 | 权限 | 用途 |
|------|------|------|
| 核心功能 | SET_WALLPAPER、READ_MEDIA_IMAGES/VIDEO、RECORD_AUDIO | 设置壁纸、导入本地壁纸、音频可视化壁纸 |
| 设备互联 | ACCESS_LOCAL_NETWORK、CHANGE_WIFI_MULTICAST_STATE、ACCESS_WIFI_STATE | 局域网发现电脑并传输壁纸 |
| 传感器 | HIGH_SAMPLING_RATE_SENSORS + 陀螺仪 | 移动设备时壁纸产生视差效果 |
| 常规 | INTERNET、ACCESS_NETWORK_STATE、WAKE_LOCK、POST_NOTIFICATIONS、FOREGROUND_SERVICE 等 | 联网、传输进度通知、后台服务保活 |

无通讯录、短信、电话、定位等敏感权限。

## 4. 隐私与合规 ✅

- 内置隐私政策（2026-12-10 生效）声明：**不使用任何追踪器/Cookies、不收集个人信息、不与第三方共享数据**。
- 唯一采集的数据是**陀螺仪传感器数据**，仅用于壁纸视差效果，App 内本地处理。
- 录音权限仅用于实时音频可视化，不存储不上传。
- **交叉验证**：对两个 DEX 做 SDK 包名扫描，未发现任何广告/统计/推送 SDK（无 Firebase、友盟、Bugly、AdMob 等）；第三方许可清单仅为 LZ4、FreeType 等开源组件。声明属实。

## 5. 技术架构

- **语言/框架**：Kotlin 为主 + AndroidX + Gson + Material 3 + Kotlin 协程，共 9053 个类（自有类 429 个，模块 `weclient` 应用层 + `weutil` 工具层）。
- **核心引擎**：`libscenejni.so` 渲染引擎 —— arm64-v8a 版 49 MB、armeabi-v7a 版 35 MB，负责壁纸场景的实时渲染（基于 C++ 场景引擎）。
- **内置资源**：9 款示例壁纸（`.mpkg`）、521 个材质、160 个着色器、9 个 3D 模型、20 种字体、79 种语言本地化。
- 应用只访问官方域名（wallpaperengine.io / help.wallpaperengine.io）及工信部备案查询，无异常外联地址。

## 6. 评估结论

正规、隐私友好的官方动态壁纸应用。体积大主要源于内置渲染引擎和大量图形资源，而非冗余代码或数据收集组件。权限申请与功能一一对应，无过度索权，未发现恶意行为或隐蔽追踪。

## 7. 分析方法

| 手段 | 用途 |
|------|------|
| androguard | 解析 AndroidManifest.xml、DEX 类结构、字符串常量 |
| keytool | 验证签名证书 |
| unzip / strings | 统计资源构成、探测第三方 SDK |
| jadx / apktool | 反编译源码、回编译改造 |
| ADB | 真机验证、界面操作、状态检查 |
