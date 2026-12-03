> **launch_at_startup is built on [nativeapi](https://github.com/libnativeapi/nativeapi)**, a
> Dart/Flutter binding of one C++ core library ([libnativeapi/nativeapi](https://github.com/libnativeapi/nativeapi))
> shared by macOS, Windows and Linux. Coming from 0.5.x? See [Upgrading from 0.5.x](#upgrading-from-05x).

> **Issues:** Please report bugs and feature requests in [nativeapi issues](https://github.com/libnativeapi/nativeapi/issues). Include the package name, version, operating system, and a minimal reproduction.

# launch_at_startup

[![pub version][pub-image]][pub-url] [![][discord-image]][discord-url]

[pub-image]: https://img.shields.io/pub/v/launch_at_startup.svg
[pub-url]: https://pub.dev/packages/launch_at_startup
[discord-image]: https://img.shields.io/discord/884679008049037342.svg
[discord-url]: https://discord.gg/zPa6EZ2jqb

This package lets Flutter desktop apps register and unregister themselves to start automatically at user login on macOS, Windows, and Linux.

English | [简体中文](./README-ZH.md)

---

<!-- START doctoc generated TOC please keep comment here to allow auto update -->
<!-- DON'T EDIT THIS SECTION, INSTEAD RE-RUN doctoc TO UPDATE -->

- [Platform Support](#platform-support)
- [Quick Start](#quick-start)
  - [Installation](#installation)
    - [Requirements](#requirements)
  - [Usage](#usage)
    - [Upgrading from 0.5.x](#upgrading-from-05x)
    - [Moving to the native API](#moving-to-the-native-api)
- [Platform Notes](#platform-notes)
- [Who's using it?](#whos-using-it)
- [API](#api)
  - [Native API](#native-api)
- [License](#license)

<!-- END doctoc generated TOC please keep comment here to allow auto update -->

## Platform Support

| Linux | macOS | Windows |
| :---: | :---: | :-----: |
|  ✔️   |  ✔️   |   ✔️    |

No manual macOS Xcode, Swift Package Manager, or `MethodChannel` setup is required anymore.

## Quick Start

### Installation

Add this to your package's `pubspec.yaml` file:

```yaml
dependencies:
  launch_at_startup: ^0.6.0
```

Or

```yaml
dependencies:
  launch_at_startup:
    git:
      url: https://github.com/leanflutter/launch_at_startup.git
      ref: main
```

#### Requirements

- Flutter 3.50 / Dart 3.14 or later.
- macOS 10.15 or later to build; macOS 13.0 (Ventura) or later at runtime for `SMAppService` (`LaunchAtLogin.isSupported()` returns `false` on older macOS).
- Linux build machines need GTK 3, X11, and Xi development files:

```sh
sudo apt-get install libgtk-3-dev libx11-dev libxi-dev
```

### Usage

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

You can also specify a custom identifier, display name, executable path, and launch arguments (where supported):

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

> The [example app](./example) of this package covers the 0.5.x compatible API.

#### Upgrading from 0.5.x

Code written for `launch_at_startup` 0.5.x keeps working by importing
`package:launch_at_startup/legacy.dart` instead of
`package:launch_at_startup/launch_at_startup.dart`. It provides the old `launchAtStartup`
and `LaunchAtStartup` API on top of `nativeapi`'s `LaunchAtLogin`.

The import has to change on purpose: `legacy.dart` is a bridge, not the future of this
package. Its classes are marked `@Deprecated` and **will be removed in a later
release** — move to the native API above when you can.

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

What differs from 0.5.x:

- Builds require Flutter 3.50 / Dart 3.14 and macOS 10.15 (0.5.x: Flutter 3.3). The `win32_registry` dependency is gone.
- **macOS**: No `sindresorhus/LaunchAtLogin` SwiftPM dependency, Run Script Phase, or `MainFlutterWindow.swift` `FlutterMethodChannel` code is needed anymore — remove them from your macOS runner. Registration uses Apple's `SMAppService` (macOS 13.0+).
- **Windows (MSIX)**: `nativeapi` detects packaged MSIX apps automatically via `GetCurrentPackageFullName` and creates the startup `.lnk` shortcut using COM (`IShellLinkW`) instead of spawning PowerShell. The `packageName` parameter of `setup()` is deprecated and ignored.
- **Windows (unpackaged)**: Continues to write `HKCU\Software\Microsoft\Windows\CurrentVersion\Run` and honors/clears `Explorer\StartupApproved\Run`, now with proper Windows command-line argument quoting.
- **Linux**: Writes `$XDG_CONFIG_HOME/autostart/<id>.desktop` (falling back to `$HOME/.config/autostart`) atomically with proper XDG `Exec=` quoting.

#### Moving to the native API

| 0.5.x (`legacy.dart`) | Native API (`launch_at_startup.dart`) |
| --- | --- |
| `launchAtStartup.setup(appName: name, appPath: path, args: args)` | `LaunchAtLogin.create()` (uses current bundle/executable automatically) or `LaunchAtLogin.createWithIdAndDisplayName(id, displayName)` + `setProgram(path, args)` |
| `await launchAtStartup.enable()` | `launchAtLogin.enable()` — synchronous `bool` |
| `await launchAtStartup.disable()` | `launchAtLogin.disable()` — synchronous `bool` |
| `await launchAtStartup.isEnabled()` | `launchAtLogin.isEnabled` — synchronous `bool` |
| — | `LaunchAtLogin.isSupported()`, `id`, `displayName`, `setDisplayName()`, `executablePath`, `arguments`, `dispose()` |

A native `LaunchAtLogin` holds a native handle: call `dispose()` when you are done with it, or let it be garbage-collected.

## Platform Notes

- **macOS**: Uses `SMAppService` (macOS 13.0+). `SMAppService` registers the main application bundle (or a bundled login item helper when constructed with the helper's bundle ID). Arbitrary executable paths and command-line arguments are not delivered by `SMAppService`.
- **Windows**: Unpackaged apps use `HKCU\Software\Microsoft\Windows\CurrentVersion\Run` and `Explorer\StartupApproved\Run`. Packaged MSIX apps use a `.lnk` shortcut in the user's Startup folder.
- **Linux**: Writes an XDG autostart `.desktop` entry under `$XDG_CONFIG_HOME/autostart/` (or `$HOME/.config/autostart/`).

## Who's using it?

- [Biyi (比译)](https://biyidev.com/) - A convenient translation and dictionary app.

## API

### Native API

`launch_at_startup` re-exports `LaunchAtLogin` from `nativeapi`.
Import `package:launch_at_startup/legacy.dart` only for code that still uses the 0.5.x API.

## License

[MIT](./LICENSE)
