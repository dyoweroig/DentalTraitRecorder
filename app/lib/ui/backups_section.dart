import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../backup/backup_service.dart';
import '../state/backup_settings.dart';
import '../state/providers.dart';

/// Settings → Backups: folder, daily backups, Back up now, and the list with Restore.
class BackupsSection extends ConsumerStatefulWidget {
  const BackupsSection({super.key});

  @override
  ConsumerState<BackupsSection> createState() => _BackupsSectionState();
}

class _BackupsSectionState extends ConsumerState<BackupsSection> {
  List<BackupInfo>? _list;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final store = ref.read(storeProvider);
    if (store == null) return;
    final service = await ref.read(backupServiceProvider.future);
    final list = await service.list(store.projectId);
    if (mounted) setState(() => _list = list);
  }

  void _message(String text) =>
      ScaffoldMessenger.of(context)..hideCurrentSnackBar()..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _run(Future<void> Function() job) async {
    setState(() => _busy = true);
    try {
      await job();
    } catch (e) {
      _message('Backup failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
      await _refresh();
    }
  }

  Future<void> _backupNow() => _run(() async {
        final service = await ref.read(backupServiceProvider.future);
        final b = await service.backup(ref.read(storeProvider)!);
        _message('Backed up to ${b!.sqlite.path}');
      });

  Future<void> _restore(BackupInfo b) => _run(() async {
        final service = await ref.read(backupServiceProvider.future);
        final dir = await ref.read(projectsDirProvider.future);
        final f = await service.restore(b, dir);
        await ref.read(registryProvider).remember(f.path, f.uri.pathSegments.last.replaceAll('.sqlite', ''));
        _message('Restored as ${f.uri.pathSegments.last}. Open it from the projects list.');
      });

  Future<void> _chooseFolder() async {
    final uri = await FilePicker.pickDirectory(dialogTitle: 'Backup folder');
    // A content:// folder (Android) cannot hold SQLite copies; Plan 2 handles Android storage.
    if (uri == null || !uri.isScheme('file')) return;
    await ref.read(backupSettingsProvider.notifier).setDir(uri.toFilePath());
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(backupSettingsProvider).value;
    final theme = Theme.of(context);
    final fmt = DateFormat('yyyy-MM-dd HH:mm');
    if (settings == null) return const LinearProgressIndicator();
    final list = _list;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(child: Text(settings.dir, style: theme.textTheme.bodySmall)),
        TextButton(onPressed: _chooseFolder, child: const Text('Change folder')),
      ]),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Back up every day and when the app closes'),
        subtitle: const Text('Keeps the 20 most recent copies of this project, each with its Excel file.'),
        value: settings.daily,
        onChanged: (on) => ref.read(backupSettingsProvider.notifier).setDaily(on),
      ),
      Align(
        alignment: Alignment.centerLeft,
        child: FilledButton.tonalIcon(
          onPressed: _busy ? null : _backupNow,
          icon: const Icon(Icons.backup_outlined),
          label: const Text('Back up now'),
        ),
      ),
      const SizedBox(height: 8),
      if (list == null)
        const LinearProgressIndicator()
      else if (list.isEmpty)
        Text('No backups yet.', style: theme.textTheme.bodySmall)
      else
        for (final b in list)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(fmt.format(b.at)),
            subtitle: Text(b.sqlite.uri.pathSegments.last),
            trailing: TextButton(onPressed: _busy ? null : () => _restore(b), child: const Text('Restore')),
          ),
    ]);
  }
}
