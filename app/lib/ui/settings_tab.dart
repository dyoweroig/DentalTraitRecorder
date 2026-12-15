import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../cloud/cloud_api.dart';
import '../cloud/team_projects.dart';
import '../data/model.dart';
import '../help/tips.dart';
import '../platform.dart';
import '../state/cloud_providers.dart';
import '../state/providers.dart';
import '../state/writer.dart';
import 'backups_section.dart';
import 'label_editor_dialog.dart';
import 'members_screen.dart';
import 'observer_dialog.dart';
import 'widgets/store_builder.dart';

/// Labels, active traits and observer of the open project.
class SettingsTab extends ConsumerWidget {
  const SettingsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogProvider).value;
    if (catalog == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return StoreBuilder<List<LabelDef>>(
      load: (s) => s.labels(),
      builder: (context, store, labels) {
        final theme = Theme.of(context);
        final access = ref.watch(editAccessProvider).value;
        // Phones never change project settings: that is done on a computer.
        final canSettings = !isMobile && (access?.settings ?? !store.isTeam);
        final api = ref.watch(cloudApiProvider);
        final server = ref.watch(activeServerUrlProvider);
        final signedIn = ref.watch(signedInEmailProvider).value != null;
        Future<bool> settings(Future<void> Function() change, {Future<void> Function()? after}) =>
            guardedSettingsChange(context, ref, change, after: after);
        Widget section(String title, [String? hint]) => Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleMedium),
              if (hint != null) Text(hint, style: theme.textTheme.bodySmall),
            ],
          ),
        );

        Future<void> deleteLabel(LabelDef l) async {
          final n = await store.labelUsage(l.id);
          if (!context.mounted) return;
          final ok = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text('Delete ${l.name}'),
              content: Text(
                n == 0
                    ? 'No unit or tooth uses this label. Delete?'
                    : 'This removes values from $n units/teeth. Delete?',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Delete'),
                ),
              ],
            ),
          );
          // The values go only once the team server took the deletion.
          if (ok == true) await settings(() => store.removeLabelDef(l.id), after: () => store.clearLabelValues(l.id));
        }

        Future<void> editLabel([LabelDef? l]) async {
          final d = await showLabelEditor(context, initial: l);
          if (d != null) await settings(() => store.saveLabel(d));
        }

        final allIds = {for (final t in catalog.traits) t.id};
        final active = store.activeTraits.isEmpty ? allIds : store.activeTraits;
        Future<void> toggle(String id, bool on) async {
          final next = {...active};
          on ? next.add(id) : next.remove(id);
          if (next.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Keep at least one trait active.')),
            );
            return;
          }
          await settings(() => store.setActiveTraits(next.length == allIds.length ? {} : next));
        }

        final groups = <String, List<dynamic>>{};
        for (final t in catalog.traits) {
          groups.putIfAbsent(t.group, () => []).add(t);
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              section(
                'Observer',
                'Saved with every tooth you record on this ${isMobile ? 'phone' : 'computer'}.',
              ),
              Row(
                children: [
                  Text(store.observer, style: theme.textTheme.titleLarge),
                  const SizedBox(width: 12),
                  TextButton(
                    onPressed: () async {
                      final id = await showObserverDialog(
                        context,
                        initial: store.observer,
                        required: false,
                      );
                      if (id == null || id.trim().isEmpty) return;
                      await store.setObserver(id.trim());
                      await ref.read(observerProvider.notifier).set(id.trim());
                    },
                    child: const Text('Change'),
                  ),
                ],
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => ref.read(tipsProvider.notifier).reset(),
                  icon: const Icon(Icons.lightbulb_outline),
                  label: const Text('Show tips again'),
                ),
              ),
              if (store.isTeam && !canSettings)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(isMobile
                        ? 'Labels and active traits are changed on a computer, by an owner.'
                        : 'Only owners change labels and active traits.', style: theme.textTheme.bodyMedium),
                ),
              section(
                'Labels',
                canSettings ? 'Drag to reorder. Labels on the individual come first in the Excel file.' : null,
              ),
              if (!canSettings)
                for (final l in labels)
                  ListTile(
                    dense: true,
                    title: Text(l.required ? '${l.name} *' : l.name),
                    subtitle: Text(l.level == LabelLevel.individual ? 'Individual' : 'Tooth'),
                  )
              else ReorderableListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: true,
                onReorderItem: (from, to) {
                  final ids = labels.map((l) => l.id).toList();
                  final id = ids.removeAt(from);
                  ids.insert(to, id);
                  settings(() => store.reorderLabels(ids));
                },
                children: [
                  for (final l in labels)
                    ListTile(
                      key: ValueKey(l.id),
                      title: Text(l.required ? '${l.name} *' : l.name),
                      subtitle: Text(
                        [
                          l.level == LabelLevel.individual
                              ? 'Individual'
                              : 'Tooth',
                          l.kind.name,
                          if (l.options.isNotEmpty) l.options.join(', '),
                        ].join(' · '),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Edit',
                            onPressed: () => editLabel(l),
                            icon: const Icon(Icons.edit_outlined),
                          ),
                          IconButton(
                            key: Key('delete-label-${l.id}'),
                            tooltip: 'Delete',
                            onPressed: () => deleteLabel(l),
                            icon: const Icon(Icons.delete_outline),
                          ),
                          const SizedBox(width: 32),
                        ],
                      ),
                    ),
                ],
              ),
              if (canSettings)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: editLabel,
                    icon: const Icon(Icons.add),
                    label: const Text('Add label'),
                  ),
                ),
              section(
                'Active traits',
                'Traits switched off are hidden in the entry form. Scores already saved stay.',
              ),
              for (final g in groups.entries) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(g.key, style: theme.textTheme.labelLarge),
                ),
                for (final t in g.value)
                  SwitchListTile(
                    key: Key('active-${t.id}'),
                    dense: true,
                    title: Text(t.name as String),
                    value: active.contains(t.id),
                    onChanged: canSettings ? (on) => toggle(t.id as String, on) : null,
                  ),
              ],
              if (store.isTeam && canSettings && api != null) ...[
                section('Team', 'Who can open this project, and what they can change.'),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => MembersScreen(api: api, projectId: store.cloudId!))),
                    icon: const Icon(Icons.group_outlined),
                    label: const Text('Members'),
                  ),
                ),
              ],
              if (!store.isTeam && !isMobile && api != null && server != null && signedIn) ...[
                section('Team', 'Upload this project to your team server so the whole team works on it.'),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: () => _share(context, ref, api, server),
                    icon: const Icon(Icons.cloud_upload_outlined),
                    label: const Text('Share with a team'),
                  ),
                ),
              ],
              if (!isMobile) ...[
                section('Backups'),
                const BackupsSection(),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<void> _share(BuildContext context, WidgetRef ref, CloudApi api, String server) async {
    final store = ref.read(storeProvider);
    if (store == null) return;
    final host = Uri.parse(server).host;
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        content: Text('Upload "${store.projectName}" to $host? Team members will see all its units and teeth.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(d, true), child: const Text('Upload')),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await moveToTeam(store, api, server);
      await ref.read(registryProvider).rememberCopy(store.projectId, store.file.path, server);
      ref.read(storeProvider.notifier).refresh();
      messenger.showSnackBar(SnackBar(content: Text('"${store.projectName}" is now a team project on $host.')));
    } on CloudOffline {
      messenger.showSnackBar(const SnackBar(
          content: Text("You're offline. The upload stopped; try again when you're back online.")));
    } on CloudDenied catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }
}
