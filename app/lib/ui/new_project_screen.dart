import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../help/help_button.dart';
import '../help/help_content.dart';
import '../help/tips.dart';
import '../cloud/cloud_api.dart';
import '../cloud/team_projects.dart';
import '../data/default_labels.dart';
import '../data/files.dart';
import '../data/local_store.dart';
import '../data/model.dart';
import '../state/cloud_providers.dart';
import '../state/providers.dart';
import 'label_editor_dialog.dart';
import 'widgets/select_chips.dart';
import 'workspace_screen.dart';

class NewProjectScreen extends ConsumerStatefulWidget {
  const NewProjectScreen({super.key});

  @override
  ConsumerState<NewProjectScreen> createState() => _NewProjectScreenState();
}

class _NewProjectScreenState extends ConsumerState<NewProjectScreen> {
  final _name = TextEditingController();
  final _labels = [...defaultLabels()];
  late final Set<String> _checked = {for (final l in _labels) l.id};
  String? _error;
  bool _busy = false;
  bool _team = false;

  Future<void> _add() async {
    final l = await showLabelEditor(context);
    if (l == null) return;
    setState(() {
      _labels.add(l);
      _checked.add(l.id);
    });
  }

  Future<void> _create() async {
    final name = _name.text.trim();
    if (name.isEmpty) return setState(() => _error = 'Give the project a name');
    final observer = ref.read(observerProvider).value ?? '';
    setState(() => _busy = true);
    final dir = await ref.read(projectsDirProvider.future);
    final labels = [for (final l in _labels) if (_checked.contains(l.id)) l];
    final LocalStore store;
    final api = ref.read(cloudApiProvider);
    final server = ref.read(activeServerUrlProvider);
    if (_team && api != null && server != null) {
      final folder = Directory(
          '${dir.path}${Platform.pathSeparator}Team${Platform.pathSeparator}${Uri.parse(server).host}');
      await folder.create(recursive: true);
      try {
        store = await createTeamProject(
            api: api, file: freeDatabaseFile(folder.path, name), name: name, observer: observer, labels: labels,
            serverUrl: server);
      } on CloudOffline {
        return setState(() {
          _busy = false;
          _error = "You're offline. A team project needs a connection to be created.";
        });
      } on CloudDenied catch (e) {
        return setState(() {
          _busy = false;
          _error = e.message;
        });
      }
      await ref.read(registryProvider).rememberCopy(store.projectId, store.file.path, server);
    } else {
      store = await LocalStore.create(freeDatabaseFile(dir.path, name), name: name, observer: observer, labels: labels);
    }
    await ref.read(registryProvider).remember(store.file.path, name);
    ref.read(storeProvider.notifier).set(store);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const WorkspaceScreen()));
  }

  Widget _labelTile(LabelDef l) => CheckboxListTile(
        key: Key('label-${l.id}'),
        value: _checked.contains(l.id),
        onChanged: (v) => setState(() => v == true ? _checked.add(l.id) : _checked.remove(l.id)),
        title: Text(l.name),
        subtitle: Text(switch (l.kind) {
          LabelKind.choice => l.options.join(' · '),
          LabelKind.number => 'Number',
          LabelKind.text => 'Text',
        }),
        dense: true,
      );

  @override
  Widget build(BuildContext context) {
    final individual = _labels.where((l) => l.level == LabelLevel.individual);
    final tooth = _labels.where((l) => l.level == LabelLevel.tooth);
    final title = Theme.of(context).textTheme.titleMedium;
    final server = ref.watch(activeServerUrlProvider);
    final signedIn = ref.watch(signedInEmailProvider).value != null;
    return Scaffold(
      appBar: AppBar(title: const Text('New project'), actions: const [HelpButton(HelpTopic.newProject)]),
      body: TipHost(topic: HelpTopic.newProject, child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(padding: const EdgeInsets.all(20), children: [
            TextField(
              key: const Key('project-name'),
              controller: _name,
              autofocus: true,
              decoration: InputDecoration(labelText: 'Project name', hintText: 'e.g. Necropolis 2026', errorText: _error),
              onChanged: (_) => setState(() => _error = null),
            ),
            if (server != null && signedIn) ...[
              const SizedBox(height: 24),
              Text('Where', style: title),
              const SizedBox(height: 8),
              SelectChips<bool>(
                values: const [false, true],
                label: (team) => team ? 'Team server (${Uri.parse(server).host})' : 'This computer',
                selected: {_team},
                multi: false,
                keyPrefix: 'where',
                onChanged: (v) => setState(() => _team = v.isEmpty ? _team : v.first),
              ),
            ],
            const SizedBox(height: 24),
            Text('Labels', style: title),
            const Text('Untick the labels you do not need. You can add, change or remove labels later in Settings.'),
            const SizedBox(height: 12),
            Text('For each individual or isolated tooth', style: Theme.of(context).textTheme.labelLarge),
            ...individual.map(_labelTile),
            const SizedBox(height: 8),
            Text('For each tooth', style: Theme.of(context).textTheme.labelLarge),
            ...tooth.map(_labelTile),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(onPressed: _add, icon: const Icon(Icons.add), label: const Text('Add label')),
            ),
            const SizedBox(height: 24),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(onPressed: _busy ? null : _create, child: const Text('Create')),
            ),
          ]),
        ),
      )),
    );
  }
}
