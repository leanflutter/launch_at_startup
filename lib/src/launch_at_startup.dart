// ignore_for_file: deprecated_member_use_from_same_package

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:nativeapi/nativeapi.dart' as native;

import 'deprecation.dart';

/// Backend handle used by [LaunchAtStartup] so tests can stub native calls.
@visibleForTesting
abstract interface class LaunchAtLoginBackend {
  bool setProgram(String executablePath, List<String> arguments);
  bool enable();
  bool disable();
  bool get isEnabled;
  void dispose();
}

final class _NativeLaunchAtLoginBackend implements LaunchAtLoginBackend {
  _NativeLaunchAtLoginBackend(this._handle);

  final native.LaunchAtLogin _handle;

  @override
  bool setProgram(String executablePath, List<String> arguments) =>
      _handle.setProgram(executablePath, arguments);

  @override
  bool enable() => _handle.enable();

  @override
  bool disable() => _handle.disable();

  @override
  bool get isEnabled => _handle.isEnabled;

  @override
  void dispose() => _handle.dispose();
}

LaunchAtLoginBackend? _defaultBackendFactory(String id, String displayName) {
  final handle = native.LaunchAtLogin.createWithIdAndDisplayName(
    id,
    displayName,
  );
  if (handle == null) return null;
  return _NativeLaunchAtLoginBackend(handle);
}

/// The 0.5.x `launchAtStartup`, on top of nativeapi's `LaunchAtLogin`.
@Deprecated(kLegacyDeprecation)
class LaunchAtStartup {
  LaunchAtStartup._({
    LaunchAtLoginBackend? Function(String id, String displayName)?
    backendFactory,
  }) : _backendFactory = backendFactory ?? _defaultBackendFactory;

  /// Creates an isolated instance with a custom backend factory for testing.
  @visibleForTesting
  factory LaunchAtStartup.test({
    required LaunchAtLoginBackend? Function(String id, String displayName)
    backendFactory,
  }) = LaunchAtStartup._;

  /// The shared instance of [LaunchAtStartup].
  static final LaunchAtStartup instance = LaunchAtStartup._();

  final LaunchAtLoginBackend? Function(String id, String displayName)
  _backendFactory;
  LaunchAtLoginBackend? _backend;

  /// Configures the app identifier, executable path, and optional launch
  /// arguments used by [enable], [disable], and [isEnabled].
  ///
  /// [packageName] is ignored: nativeapi detects MSIX packages automatically.
  void setup({
    required String appName,
    required String appPath,
    @Deprecated(
      'nativeapi detects MSIX packages automatically; packageName is ignored.',
    )
    String? packageName,
    List<String> args = const [],
  }) {
    _backend?.dispose();
    _backend = null;

    if (kIsWeb) return;

    final backend = _backendFactory(appName, appName);
    if (backend == null) return;
    backend.setProgram(appPath, args);
    _backend = backend;
  }

  /// Sets your app to auto-launch at startup.
  Future<bool> enable() async {
    final backend = _backend;
    if (backend == null) {
      throw UnsupportedError('enable');
    }
    return backend.enable();
  }

  /// Disables your app from auto-launching at startup.
  Future<bool> disable() async {
    final backend = _backend;
    if (backend == null) {
      throw UnsupportedError('disable');
    }
    return backend.disable();
  }

  /// Reports whether auto-launch at startup is currently enabled.
  Future<bool> isEnabled() async {
    final backend = _backend;
    if (backend == null) {
      throw UnsupportedError('isEnabled');
    }
    return backend.isEnabled;
  }

  /// Disposes the underlying native handle and clears the configured state.
  @visibleForTesting
  void reset() {
    _backend?.dispose();
    _backend = null;
  }
}

@Deprecated(kLegacyDeprecation)
final LaunchAtStartup launchAtStartup = LaunchAtStartup.instance;
