## 0.6.0

launch_at_startup is now built on [nativeapi](https://pub.dev/packages/nativeapi): the
per-platform Dart/MethodChannel/PowerShell implementations and `win32_registry`
dependency are gone, and one C++ core drives macOS, Windows and Linux.

* **Breaking:** `package:launch_at_startup/launch_at_startup.dart` exports the native
  `LaunchAtLogin` API from `nativeapi`.
* The 0.5.x API moved to `package:launch_at_startup/legacy.dart`: `launchAtStartup` and
  `LaunchAtStartup` backed by `LaunchAtLogin`. Existing apps change one import. It is a
  bridge: everything in it is `@Deprecated` and will be removed in a later release.
* **Breaking:** requires Flutter 3.50 / Dart 3.14, `nativeapi` 0.6.3, and macOS 10.15
  (macOS 13.0+ at runtime for `SMAppService`).
* **macOS:** No manual Xcode, `sindresorhus/LaunchAtLogin` SwiftPM, Run Script Phase, or
  `MethodChannel` setup is needed anymore.
* **Windows:** MSIX apps are detected automatically via `GetCurrentPackageFullName` and
  registered via COM (`IShellLinkW`) instead of PowerShell; `setup(packageName:)` is
  deprecated and ignored.
* **Linux:** Writes `$XDG_CONFIG_HOME/autostart/<id>.desktop` atomically with XDG
  `Exec=` argument quoting.

## 0.5.1

- MSIX support args #37

## 0.4.0

- Update plugin to use win32_registry version 2.0.0 #33

## 0.3.1

- fix: web build error.

## 0.3.0

* [windows] Add MSIX app support
* [windows] fix: detect disabled/enabled register (#26)
* [macos] macOS support API change to allow App Sandbox mode #27

## 0.2.2

* add startup args for linux (#19)

## 0.2.1

* feat: add interactive process type to MacOS #16

## 0.2.0

- fix: web compile error #14

## 0.1.9

- bump win32_registry to 1.0.2 #12

## 0.1.8

- [windows] Fix incorrect setting/checking of registry value #10

## 0.1.7

- [windows] Replace `win32` with `win32_registry`

## 0.1.6

- [windows] fix: use correct max length of registry key #

## 0.1.5

- [linux] Fixed wrong app name when writing .desktop file. #4

## 0.1.4

- `pubspec.yaml` adds platforms field.

## 0.1.3

- #3 Fix  No such file or directory error.

## 0.1.2

- #2 Fixed build web error.

## 0.1.1

- Supported `linux` platform.

## 0.1.0

- First release.
