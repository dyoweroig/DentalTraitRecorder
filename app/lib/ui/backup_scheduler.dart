import 'dart:async';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/backup_settings.dart';
import '../state/providers.dart';

/// While a project is open and daily backups are on: backs it up when the last backup is a day old
/// (checked every hour) and once more when the app closes, skipping a project that has not changed.
class BackupScheduler extends ConsumerStatefulWidget {
  const BackupScheduler({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<BackupScheduler> createState() => _BackupSchedulerState();
}

class _BackupSchedulerState extends ConsumerState<BackupScheduler> {
  Timer? _timer;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(hours: 1), (_) => _backup(dueOnly: true));
    _lifecycle = AppLifecycleListener(onExitRequested: () async {
      await _backup(dueOnly: false);
      return AppExitResponse.exit;
    });
  }

  Future<void> _backup({required bool dueOnly}) async {
    final store = ref.read(storeProvider);
    if (store == null) return;
    try {
      final settings = await ref.read(backupSettingsProvider.future);
      if (!settings.daily) return;
      final service = await ref.read(backupServiceProvider.future);
      if (dueOnly) {
        final last = await service.latest(store.projectId);
        if (last != null && DateTime.now().difference(last.at) < const Duration(days: 1)) return;
      }
      await service.backup(store, onlyIfChanged: true);
    } catch (e) {
      debugPrint('Backup failed: $e');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(storeProvider, (before, now) {
      if (now != null && now != before) _backup(dueOnly: true);
    });
    return widget.child;
  }
}
