// ignore_for_file: deprecated_member_use

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:launch_at_startup/legacy.dart';
import 'package:package_info_plus/package_info_plus.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb) {
    final packageInfo = await PackageInfo.fromPlatform();
    launchAtStartup.setup(
      appName: packageInfo.appName,
      appPath: Platform.resolvedExecutable,
    );
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: HomePage());
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _isEnabled = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final isEnabled = await launchAtStartup.isEnabled();
    if (!mounted) return;
    setState(() {
      _isEnabled = isEnabled;
    });
  }

  Future<void> _handleEnable() async {
    await launchAtStartup.enable();
    await _refresh();
  }

  Future<void> _handleDisable() async {
    await launchAtStartup.disable();
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Plugin example app')),
      body: ListView(
        children: <Widget>[
          ListTile(title: const Text('enable'), onTap: _handleEnable),
          ListTile(title: const Text('disable'), onTap: _handleDisable),
          ListTile(
            title: const Text('isEnabled'),
            trailing: Text('$_isEnabled'),
          ),
        ],
      ),
    );
  }
}
