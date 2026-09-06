# Yuro

[日本語](README.md) [English](README_en.md)

一个使用 Flutter 构建的 asmr.one 第三方（非官方）客户端。

应用显示名称为 **Yuro**，Flutter 包名为 **asmrapp**，API 连接地址为 asm.one（站点：https://asmr.one ，API：https://api.asmr.one/api）。

## 项目概述

Yuro 旨在通过精美的动画和现代化的用户界面，提供流畅愉悦的 ASMR 聆听体验。

## 派生关系与变更记录

本仓库是 [asmroneapp/Yuro](https://github.com/asmroneapp/Yuro) 的 GitHub 派生仓库，当前地址为 [yuchi0531/Yuro](https://github.com/yuchi0531/Yuro)。它是 asmr.one 的**第三方（非官方）**客户端，与官方无隶属关系。

相对上游的主要变更：

- 日语 UI 化及 ja/en 本地化
- Material 3 / Dynamic Color / 手动主题色
- 设置界面
- 播放速度调节与睡眠定时器
- 搜索与播放历史
- NG 过滤器
- 播放列表的增删改查
- 作品内音声的全件预取（缓存）
- 通知栏 ±15 秒快进/快退
- 平板/宽屏适配
- A-B 重复播放
- API 错误显示的友好化
- Android 16 通知权限处理
- 推荐标签图标更换

## 功能特性

- 现代化的 UI 设计
- 流畅的动画效果
- 稳定的后台播放，再也不怕被杀后台
- 全方位的智能缓存机制
  - 图片智能缓存：优化封面加载速度，告别重复加载
  - 字幕本地缓存：实现快速字幕匹配与加载
  - 音频文件缓存：减少重复下载，节省流量开销
  - 作品内音声的全件预取（缓存）：可预先缓存整部作品的音频，便于离线场景。注意：此为缓存而非永久保存，缓存可能被系统清理，不能保证完全离线
- 为服务器减轻压力
  - 智能的缓存策略确保资源高效利用
  - 懒加载机制避免无效请求
  - 合理的缓存清理机制平衡本地存储
- ASMR 播放控制
  - 播放速度调节
  - 睡眠定时器
  - A-B 重复播放
  - 通知栏 ±15 秒快进/快退
- 播放列表管理（增删改查）
- 搜索功能
- 搜索与播放历史
- 收藏功能
- NG 过滤器（按关键词隐藏作品）
- 日语 / 英语本地化（ja/en）
- Material 3 / Dynamic Color / 手动主题色
- 平板/宽屏适配
- API 错误显示的友好化
- Android 16 通知权限处理

## 开发准则

我们维护了一套完整的开发准则以确保代码质量和一致性：
- [开发准则](docs/guidelines_zh.md)

## 项目结构

<pre>
lib/
├── core/                 # 核心功能
├── data/                # 数据层
├── domain/              # 领域层
├── presentation/        # 表现层
└── common/             # 通用功能
</pre>

## 开始使用

1. 克隆仓库
```bash
git clone https://github.com/yuchi0531/Yuro.git
```

2. 安装依赖
```bash
flutter pub get
```

3. 运行应用
```bash
flutter run
```

## 构建与签名

构建发布版本：
```bash
flutter build apk --release
flutter build appbundle --release
```

签名内容通过 `android/key.properties` 读取，该文件由 Gradle 在 `android/app/build.gradle` 中加载，且已被 `.gitignore` 忽略，请勿提交到仓库。

> **注意**：当前 `android/key.properties` 指向 Android 默认的 **debug keystore**（`androiddebugkey` / `debug.keystore`）。因此 `flutter build apk --release` 生成的发布包实际是用调试密钥签名的，**不能用于正式发布**。正式发布前必须替换为自有的 **Release/Upload keystore**：
>
> 1. 用 `keytool` 生成一个 upload keystore（或使用已有的正式密钥）。
> 2. 在 `android/key.properties` 中将其 `storeFile`、`storePassword`、`keyPassword`、`keyAlias` 替换为正式值。
> 3. 将 `android/app/upload-keystore.jks` 等密钥文件置于合理位置，并确保被 `.gitignore` 忽略。
> 4. 重新执行 `flutter build apk --release` / `flutter build appbundle --release`，并核对签名指纹。

## 贡献指南

在提交贡献之前，请阅读我们的[开发准则](docs/guidelines_zh.md)。

## 许可证

本项目采用 Creative Commons 非商业性使用-相同方式共享许可证 (CC BY-NC-SA) - 查看 [LICENSE](LICENSE) 文件了解详细信息。该许可证允许他人修改和分享您的作品，但禁止商业用途，要求保留署名，并要求对修改后的作品以相同的许可证发布。

本项目派生自 [asmroneapp/Yuro](https://github.com/asmroneapp/Yuro)，是其非官方第三方客户端。原始作者的署名与许可条款沿用上游仓库，详情见上游 LICENSE。
