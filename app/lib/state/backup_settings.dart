import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../backup/backup_service.dart';
import '../data/local_store.dart';
import 'providers.dart';

class BackupSettings {
  const BackupSettings({required this.dir, required this.daily});

  /// Folder holding one subfolder per project.
  final String dir;

  /// Back up the open project once a day and when the app closes.
  final bool daily;
}

class BackupSettingsNotifier extends AsyncNotifier<BackupSettings> {
  static const dirKey = 'backup_dir';
  static const dailyKey = 'backup_daily';

  @override
  Future<BackupSettings> build() async {
    final prefs = await SharedPreferences.getInstance();
    final projects = await ref.watch(projectsDirProvider.future);
    return BackupSettings(
      dir: prefs.getString(dirKey) ?? '${projects.path}${Platform.pathSeparator}Backups',
      daily: prefs.getBool(dailyKey) ?? true,
    );
  }

  Future<void> setDir(String dir) async {
    await (await SharedPreferences.getInstance()).setString(dirKey, dir);
    ref.invalidateSelf();
  }

  Future<void> setDaily(bool on) async {
    await (await SharedPreferences.getInstance()).setBool(dailyKey, on);
    ref.invalidateSelf();
  }
}

final backupSettingsProvider =
    AsyncNotifierProvider<BackupSettingsNotifier, BackupSettings>(BackupSettingsNotifier.new);

/// One service per backup folder, so it remembers what it already backed up this session.
final backupServiceProvider = FutureProvider<BackupService>((ref) async {
  final settings = await ref.watch(backupSettingsProvider.future);
  final catalog = await ref.watch(catalogProvider.future);
  return BackupService(Directory(settings.dir), catalog: catalog);
});

/// Leaves the open project: backs it up if daily backups are on and it changed, waits for any backup still
/// writing, then closes the database so the file is free.
Future<void> closeProject(CurrentStore current, BackupService? service, {bool backUp = false}) async {
  final LocalStore? store = current.current;
  if (store == null) return;
  current.set(null);
  await current.runCloseHooks();
  if (service != null) {
    if (backUp) {
      try {
        await service.backup(store, onlyIfChanged: true);
      } catch (_) {
        // A failed backup must not keep the project open.
      }
    }
    await service.idle;
  }
  await store.close();
}
