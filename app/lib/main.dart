import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import 'cloud/cloud_connection.dart';
import 'cloud/system_proxy.dart';
import 'platform.dart';
import 'state/cloud_providers.dart';
import 'ui/backup_scheduler.dart';
import 'ui/home_screen.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Platform.isWindows) HttpOverrides.global = SystemProxyOverrides();
  runApp(ProviderScope(overrides: await restoreTeamServer(), child: const DtrApp()));
}

/// Reconnects to the team server saved on this device, if any. A failure leaves the app local, with a message.
Future<List<Override>> restoreTeamServer({CloudStarter? starter}) async {
  final saved = await CloudConnectionStore().load();
  if (saved == null) return const [];
  try {
    final client = await (starter ?? SupabaseStarter()).start(saved);
    return [runtimeCloudProvider.overrideWith(() => RuntimeCloudNotifier(RuntimeCloud(saved, client)))];
  } catch (_) {
    return [
      cloudRestoreProblemProvider.overrideWithValue(
          "Couldn't reconnect to ${saved.host}. Your local projects still work; try Connect to a team again."),
    ];
  }
}

class DtrApp extends StatelessWidget {
  const DtrApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Dental Trait Recorder',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        builder: isMobile ? null : (context, child) => BackupScheduler(child: child!),
        home: const HomeScreen(),
      );
}
