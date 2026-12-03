> **launch_at_startup 现已基于 [nativeapi](https://github.com/libnativeapi/nativeapi) 构建**，
> 由一套共享的 C++ 核心库（[libnativeapi/nativeapi](https://github.com/libnativeapi/nativeapi)）同时驱动 macOS、Windows 和 Linux。
> 从 0.5.x 升级？请参阅 [从 0.5.x 升级](#从-05x-升级)。

> **问题反馈：** 请在 [nativeapi issues](https://github.com/libnativeapi/nativeapi/issues) 提交 bug 报告或功能建议，并附上包名、版本、操作系统及最小复现步骤。

# launch_at_startup

[![pub version][pub-image]][pub-url] [![][discord-image]][discord-url]

[pub-image]: https://img.shields.io/pub/v/launch_at_startup.svg
[pub-url]: https://pub.dev/packages/launch_at_startup
[discord-image]: https://img.shields.io/discord/884679008049037342.svg
[discord-url]: https://discord.gg/zPa6EZ2jqb

这个包允许 Flutter 桌面应用在 macOS、Windows 和 Linux 上注册或取消用户登录时自动启动。

[English](./README.md) | 简体中文

---

<!-- START doctoc generated TOC please keep comment here to allow auto update -->
<!-- DON'T EDIT THIS SECTION, INSTEAD RE-RUN doctoc TO UPDATE -->

- [平台支持](#平台支持)
- [快速开始](#快速开始)
  - [安装](#安装)
    - [环境要求](#环境要求)
  - [用法](#用法)
    - [从 0.5.x 升级](#从-05x-升级)
    - [迁移到原生 API](#迁移到原生-api)
- [平台说明](#平台说明)
- [谁在使用它？](#谁在使用它)
- [API](#api)
  - [原生 API](#原生-api)
- [许可证](#许可证)

<!-- END doctoc generated TOC please keep comment here to allow auto update -->

## 平台支持

| Linux | macOS | Windows |
| :---: | :---: | :-----: |
|  ✔️   |  ✔️   |   ✔️    |

macOS 不再需要手动配置 Xcode、Swift Package Manager 或 `MethodChannel`。

## 快速开始

### 安装

将此添加到你的项目的 `pubspec.yaml` 文件中：

```yaml
dependencies:
  launch_at_startup: ^0.6.0
```

或

```yaml
dependencies:
  launch_at_startup:
    git:
      url: https://github.com/leanflutter/launch_at_startup.git
      ref: main
```

#### 环境要求

- Flutter 3.50 / Dart 3.14 或更高版本。
- macOS 10.15 或更高版本用于构建；运行时需要 macOS 13.0（Ventura）或更高版本以使用 `SMAppService`（在更早的 macOS 上 `LaunchAtLogin.isSupported()` 返回 `false`）。
- Linux 构建环境需要安装 GTK 3、X11 和 Xi 开发库：

```sh
sudo apt-get install libgtk-3-dev libx11-dev libxi-dev
```

### 用法

```dart
import 'package:launch_at_startup/launch_at_startup.dart';

if (LaunchAtLogin.isSupported()) {
  final launchAtLogin = LaunchAtLogin.create()!;
  try {
    launchAtLogin.enable();
    print('enabled: ${launchAtLogin.isEnabled}');

    launchAtLogin.disable();
  } finally {
    launchAtLogin.dispose();
  }
}
```

也可以自定义标识符、显示名称、可执行文件路径和启动参数（在支持的平台上）：

```dart
final launchAtLogin = LaunchAtLogin.createWithIdAndDisplayName(
  'com.example.myapp',
  'MyApp',
)!;
try {
  launchAtLogin.setProgram('/path/to/myapp', ['--minimized']);
  launchAtLogin.enable();
} finally {
  launchAtLogin.dispose();
}
```

> 本包的 [示例应用](./example) 展示了 0.5.x 兼容 API 的用法。

#### 从 0.5.x 升级

为 `launch_at_startup` 0.5.x 编写的代码只需将导入路径从
`package:launch_at_startup/launch_at_startup.dart` 改为
`package:launch_at_startup/legacy.dart` 即可继续工作。它在 `nativeapi` 的 `LaunchAtLogin` 之上提供了旧版 `launchAtStartup` 与 `LaunchAtStartup` API。

刻意要求更改导入路径是因为 `legacy.dart` 只是过渡桥接，而非本包的未来形态。其中的类均已标记 `@Deprecated`，**将在后续版本中移除**，请尽快迁移至上方的原生 API。

```dart
import 'dart:io';

import 'package:launch_at_startup/legacy.dart';
import 'package:package_info_plus/package_info_plus.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final packageInfo = await PackageInfo.fromPlatform();
  launchAtStartup.setup(
    appName: packageInfo.appName,
    appPath: Platform.resolvedExecutable,
  );

  await launchAtStartup.enable();
  final isEnabled = await launchAtStartup.isEnabled();
  await launchAtStartup.disable();
}
```

与 0.5.x 的差异：

- 构建需要 Flutter 3.50 / Dart 3.14 及 macOS 10.15（0.5.x 为 Flutter 3.3）。已移除 `win32_registry` 依赖。
- **macOS**：不再需要 `sindresorhus/LaunchAtLogin` SwiftPM 依赖、Run Script Phase 或 `MainFlutterWindow.swift` 中的 `FlutterMethodChannel` 代码——请从 macOS Runner 中移除这些旧配置。现直接通过 Apple 的 `SMAppService`（macOS 13.0+）注册。
- **Windows（MSIX）**：`nativeapi` 会通过 `GetCurrentPackageFullName` 自动识别 MSIX 打包应用，并使用 COM（`IShellLinkW`）在启动目录创建 `.lnk` 快捷方式，不再调用 PowerShell。`setup()` 的 `packageName` 参数已弃用并会被忽略。
- **Windows（非打包应用）**：继续使用 `HKCU\Software\Microsoft\Windows\CurrentVersion\Run` 与 `Explorer\StartupApproved\Run`，并正确处理命令行参数引号转义。
- **Linux**：以原子写入方式管理 `$XDG_CONFIG_HOME/autostart/<id>.desktop`（回退至 `$HOME/.config/autostart`），并按 XDG 规范对 `Exec=` 参数进行转义。

#### 迁移到原生 API

| 0.5.x (`legacy.dart`) | 原生 API (`launch_at_startup.dart`) |
| --- | --- |
| `launchAtStartup.setup(appName: name, appPath: path, args: args)` | `LaunchAtLogin.create()`（自动使用当前应用/可执行文件）或 `LaunchAtLogin.createWithIdAndDisplayName(id, displayName)` + `setProgram(path, args)` |
| `await launchAtStartup.enable()` | `launchAtLogin.enable()` — 同步返回 `bool` |
| `await launchAtStartup.disable()` | `launchAtLogin.disable()` — 同步返回 `bool` |
| `await launchAtStartup.isEnabled()` | `launchAtLogin.isEnabled` — 同步返回 `bool` |
| — | `LaunchAtLogin.isSupported()`、`id`、`displayName`、`setDisplayName()`、`executablePath`、`arguments`、`dispose()` |

原生 `LaunchAtLogin` 持有底层原生句柄：使用完毕后请调用 `dispose()`，或等待垃圾回收释放。

## 平台说明

- **macOS**：使用 `SMAppService`（macOS 13.0+）。`SMAppService` 用于注册主应用包（或以辅助程序 bundle ID 构造时注册内置登录项 helper），不支持任意外部可执行文件路径，也不传递命令行参数。
- **Windows**：非打包应用使用 `HKCU\Software\Microsoft\Windows\CurrentVersion\Run` 与 `Explorer\StartupApproved\Run`；MSIX 打包应用在用户启动文件夹中创建 `.lnk` 快捷方式。
- **Linux**：在 `$XDG_CONFIG_HOME/autostart/`（或 `$HOME/.config/autostart/`）下写入 XDG 自启动 `.desktop` 文件。

## 谁在使用它？

- [Biyi (比译)](https://biyidev.com/) - 一个便捷的翻译和词典应用程序。

## API

### 原生 API

`launch_at_startup` 直接重导出 `nativeapi` 中的 `LaunchAtLogin`。
仅在仍使用 0.5.x API 的代码中导入 `package:launch_at_startup/legacy.dart`。

## 许可证

[MIT](./LICENSE)
