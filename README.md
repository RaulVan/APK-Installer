# APK Installer

macOS 右键一键安装 APK 到 Android 手机，支持多设备选择。

## 功能

- 右键 APK → 打开方式 → 一键安装
- 多设备自动弹出选择（显示设备型号）
- 支持拖放、双击、命令行

## 安装

```bash
./setup.sh
```

## 使用

右键 `.apk` 文件 → 「打开方式」→「APK Installer」

**设为默认**（可选）：右键 APK →「显示简介」→「打开方式」选「APK Installer」→「全部更改」

## 前置要求

### ADB

```bash
brew install android-platform-tools
```

或安装 [Android Studio](https://developer.android.com/studio)

### 手机

1. 「设置」→「关于手机」→ 连点「版本号」7 次
2. 「开发者选项」→ 启用「USB 调试」
3. USB 连接后在手机上授权调试

## 故障排除

| 问题 | 解决方案 |
|------|----------|
| 未检测到设备 | 检查 USB 线是否支持数据传输；重新授权调试 |
| 未找到 ADB | 运行 `adb version` 检查安装 |
| 安装失败 | 检查 APK 完整性；确认存储空间；尝试先卸载旧版本 |
| 应用被阻止 | 「系统设置」→「隐私与安全性」→「仍要打开」|

## 卸载

```bash
rm -rf /Applications/APKInstaller.app
```
