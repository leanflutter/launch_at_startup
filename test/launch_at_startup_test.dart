// ignore_for_file: deprecated_member_use

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:launch_at_startup/launch_at_startup.dart' as native_api;
import 'package:launch_at_startup/legacy.dart';

final class _FakeLaunchAtLoginBackend implements LaunchAtLoginBackend {
  _FakeLaunchAtLoginBackend(this.id, this.displayName);

  final String id;
  final String displayName;
  String? executablePath;
  List<String> arguments = const [];
  bool enabled = false;
  bool enableResult = true;
  bool disableResult = true;
  bool disposed = false;

  @override
  bool setProgram(String executablePath, List<String> arguments) {
    this.executablePath = executablePath;
    this.arguments = List<String>.of(arguments);
    return true;
  }

  @override
  bool enable() {
    if (enableResult) enabled = true;
    return enableResult;
  }

  @override
  bool disable() {
    if (disableResult) enabled = false;
    return disableResult;
  }

  @override
  bool get isEnabled => enabled;

  @override
  void dispose() {
    disposed = true;
  }
}

void main() {
  group(
    'Native API export (package:launch_at_startup/launch_at_startup.dart)',
    () {
      test('re-exports LaunchAtLogin and configures properties', () {
        final supported = native_api.LaunchAtLogin.isSupported();
        expect(supported, isA<bool>());

        final manager = native_api.LaunchAtLogin.createWithIdAndDisplayName(
          'dev.leanflutter.launch_at_startup.test',
          'LaunchAtStartupTest',
        );
        expect(manager, isNotNull);
        try {
          expect(manager!.id, 'dev.leanflutter.launch_at_startup.test');
          expect(manager.displayName, 'LaunchAtStartupTest');

          expect(manager.setDisplayName('UpdatedName'), isTrue);
          expect(manager.displayName, 'UpdatedName');

          expect(
            manager.setProgram(Platform.resolvedExecutable, const [
              '--minimized',
              '--silent',
            ]),
            isTrue,
          );
          expect(manager.executablePath, Platform.resolvedExecutable);
          expect(manager.arguments, const ['--minimized', '--silent']);
        } finally {
          manager?.dispose();
        }
      });
    },
  );

  group('Legacy API (package:launch_at_startup/legacy.dart)', () {
    test('throws UnsupportedError before setup() is called', () async {
      final legacy = LaunchAtStartup.test(
        backendFactory: (id, displayName) =>
            _FakeLaunchAtLoginBackend(id, displayName),
      );

      await expectLater(legacy.isEnabled(), throwsUnsupportedError);
      await expectLater(legacy.enable(), throwsUnsupportedError);
      await expectLater(legacy.disable(), throwsUnsupportedError);
    });

    test(
      'delegates setup, enable, disable, and isEnabled to backend',
      () async {
        final created = <_FakeLaunchAtLoginBackend>[];
        final legacy = LaunchAtStartup.test(
          backendFactory: (id, displayName) {
            final backend = _FakeLaunchAtLoginBackend(id, displayName);
            created.add(backend);
            return backend;
          },
        );

        legacy.setup(
          appName: 'MyApp',
          appPath: '/path/to/myapp',
          packageName: 'com.example.myapp',
          args: const ['--minimized'],
        );

        expect(created, hasLength(1));
        expect(created.first.id, 'MyApp');
        expect(created.first.displayName, 'MyApp');
        expect(created.first.executablePath, '/path/to/myapp');
        expect(created.first.arguments, const ['--minimized']);
        expect(await legacy.isEnabled(), isFalse);

        expect(await legacy.enable(), isTrue);
        expect(await legacy.isEnabled(), isTrue);

        expect(await legacy.disable(), isTrue);
        expect(await legacy.isEnabled(), isFalse);

        // Re-configuring disposes the previous backend handle.
        legacy.setup(appName: 'MyApp2', appPath: '/path/to/myapp2');
        expect(created, hasLength(2));
        expect(created.first.disposed, isTrue);
        expect(created.last.disposed, isFalse);

        legacy.reset();
        expect(created.last.disposed, isTrue);
        await expectLater(legacy.isEnabled(), throwsUnsupportedError);
      },
    );

    test('singleton setup() works with native LaunchAtLogin handle', () async {
      addTearDown(launchAtStartup.reset);

      launchAtStartup.setup(
        appName: 'launch_at_startup_unit_test',
        appPath: Platform.resolvedExecutable,
      );

      // Querying isEnabled must succeed without throwing or mutating OS state.
      expect(await launchAtStartup.isEnabled(), isA<bool>());
    });
  });
}
