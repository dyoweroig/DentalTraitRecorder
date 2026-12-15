import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../app_info.dart';
import '../data/model.dart';
import '../export/excel_export.dart';
import '../platform.dart';
import '../state/providers.dart';
import 'widgets/select_chips.dart';

/// Where workbooks are written: the Exports folder on a computer, the app's temporary folder on a phone.
final exportDirProvider = FutureProvider<Directory>((ref) async {
  if (isMobile) return getTemporaryDirectory();
  return Directory('${(await ref.read(projectsDirProvider.future)).path}${Platform.pathSeparator}Exports');
});

/// Opens the phone's share sheet with a file (replaceable in tests).
final shareFileProvider = Provider<Future<void> Function(String path, String subject)>(
  (ref) => (path, subject) async {
    await SharePlus.instance.share(ShareParams(files: [XFile(path)], subject: subject));
  },
);

/// Asks how to split the summary and writes the workbook: on a computer to the Exports folder (and says
/// where), on a phone to a temporary file handed to the share sheet.
Future<void> showExportDialog(BuildContext context) =>
    showDialog<void>(context: context, builder: (_) => const ExportDialog());

class ExportDialog extends ConsumerStatefulWidget {
  const ExportDialog({super.key});

  @override
  ConsumerState<ExportDialog> createState() => _ExportDialogState();
}

class _ExportDialogState extends ConsumerState<ExportDialog> {
  List<LabelDef>? _labels;
  LabelDef? _groupBy;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    ref.read(storeProvider)!.labels().then((l) {
      if (mounted) setState(() => _labels = l.where((d) => d.level == LabelLevel.individual).toList());
    });
  }

  Future<void> _export() async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final store = ref.read(storeProvider)!;
      final catalog = await ref.read(catalogProvider.future);
      final dir = await ref.read(exportDirProvider.future);
      await dir.create(recursive: true);
      final f = await exportWorkbook(store, catalog, dir, groupByLabelId: _groupBy?.id, appVersion: appVersion);
      final share = ref.read(shareFileProvider);
      if (mounted) Navigator.pop(context);
      if (isMobile) {
        await share(f.path, store.projectName);
      } else {
        messenger.showSnackBar(SnackBar(content: Text('Saved ${f.path}'), duration: const Duration(seconds: 8)));
      }
    } catch (e) {
      if (mounted) setState(() => _busy = false);
      messenger.showSnackBar(SnackBar(content: Text('Export failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final labels = _labels;
    return AlertDialog(
      title: const Text('Export to Excel'),
      content: SizedBox(
        width: 420,
        child: labels == null
            ? const LinearProgressIndicator()
            : Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Split summary by (optional)'),
                const SizedBox(height: 8),
                if (labels.isEmpty) Text('No individual labels.', style: Theme.of(context).textTheme.bodySmall),
                SelectChips<LabelDef>(
                  values: labels,
                  label: (l) => l.name,
                  selected: {?_groupBy},
                  multi: false,
                  keyPrefix: 'group-by',
                  onChanged: (s) => setState(() => _groupBy = s.isEmpty ? null : s.first),
                ),
                const SizedBox(height: 16),
                Text('The file opens with the Irish et al. 2020 breakpoints. You can switch to Custom in its '
                    'Breakpoints sheet.', style: Theme.of(context).textTheme.bodySmall),
              ]),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: _busy || labels == null ? null : _export, child: const Text('Export')),
      ],
    );
  }
}
