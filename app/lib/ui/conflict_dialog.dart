import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../catalog/catalog.dart';
import '../cloud/records.dart';
import '../cloud/sync_engine.dart';
import '../data/local_store.dart';
import '../data/model.dart';
import '../data/unit_ops.dart';
import 'conflict_diff.dart';
import 'widgets/select_chips.dart';

/// The first line of a conflict card. [name] names the unit (or unit and tooth); [newTeeth] counts teeth of
/// the unit recorded here and never uploaded, which "Delete it" would remove.
String conflictHeadline(SyncConflict c, {required String name, int newTeeth = 0}) {
  if (c.reason == 'has_teeth') return 'You deleted $name here, but teeth were added to it on another device.';
  if (c.server['deleted'] == true) {
    final lost = newTeeth == 0
        ? ''
        : ' Delete it also removes the $newTeeth ${newTeeth == 1 ? 'tooth' : 'teeth'} recorded here and not yet '
            'uploaded.';
    return c.reason == 'deleted'
        ? '$name was deleted on another device. You added teeth to it here.$lost'
        : '$name was deleted on another device. You changed it here.$lost';
  }
  return '$name was changed here and on another device.';
}

/// Lists the open project's sync conflicts; each card settles one.
Future<void> showConflictDialog(BuildContext context, SyncEngine engine) =>
    showDialog<void>(context: context, builder: (_) => _ConflictDialog(engine: engine));

class _ConflictDialog extends StatefulWidget {
  const _ConflictDialog({required this.engine});
  final SyncEngine engine;

  @override
  State<_ConflictDialog> createState() => _ConflictDialogState();
}

class _ConflictDialogState extends State<_ConflictDialog> {
  List<SyncConflict>? _conflicts;

  LocalStore get _store => widget.engine.store;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final c = await _store.conflicts();
    if (!mounted) return;
    if (c.isEmpty) return Navigator.of(context).pop();
    setState(() => _conflicts = c);
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } on DuplicateUnitCode catch (e) {
      if (mounted) _snack('The ID ${e.code} is already used.');
    } on Exception catch (e) {
      if (mounted) _snack('$e');
    }
    await widget.engine.syncNow();
    await _load();
  }

  void _snack(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) {
    final list = _conflicts;
    return AlertDialog(
      title: const Text('Changes to settle'),
      content: SizedBox(
        width: 560,
        child: list == null
            ? const LinearProgressIndicator()
            : SingleChildScrollView(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  for (final c in list)
                    _ConflictCard(key: ValueKey('${c.kind}-${c.rowId}'), conflict: c, engine: widget.engine, run: _run),
                ]),
              ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Later'))],
    );
  }
}

class _ConflictCard extends ConsumerStatefulWidget {
  const _ConflictCard({super.key, required this.conflict, required this.engine, required this.run});

  final SyncConflict conflict;
  final SyncEngine engine;
  final Future<void> Function(Future<void> Function()) run;

  @override
  ConsumerState<_ConflictCard> createState() => _ConflictCardState();
}

class _ConflictCardState extends ConsumerState<_ConflictCard> {
  final _rename = TextEditingController();
  Unit? _mine;
  Tooth? _mineTooth;
  List<LabelConflict> _clashes = const [];
  int _newTeeth = 0;
  List<LabelDef> _labelDefs = const [];
  Map<String, String> _codes = const {};
  bool _loaded = false;
  final _resolved = <String, String>{};

  SyncConflict get c => widget.conflict;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final store = widget.engine.store;
    _labelDefs = await store.labels();
    if (c.kind == 'unit') {
      _mine = (await store.unitRecord(c.rowId))?.unit;
      if (c.reason == 'code_taken') _clashes = await widget.engine.codeTakenClashes(c);
      var n = 0;
      for (final t in await store.teethOf(c.rowId)) {
        if (await store.baseVersion('tooth', t.id) == 0) n++;
      }
      _newTeeth = n;
    } else {
      _mineTooth = (await store.toothRecord(c.rowId))?.tooth;
      if (_mineTooth != null) _mine = await store.unitById(_mineTooth!.unitId);
      final theirUnit = await store.unitById(ToothRecord.fromJson(c.server).tooth.unitId);
      _codes = {
        for (final u in [_mine, theirUnit])
          if (u != null) u.id: u.code,
      };
    }
    if (mounted) setState(() => _loaded = true);
  }

  Widget _versions(List<FieldDiff> diffs) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (diffs.isEmpty) const Text('Both versions hold the same data.'),
        for (final d in diffs) ...[
          const SizedBox(height: 4),
          Text(d.name, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text('This device: ${d.mine}'),
          Text('Team server: ${d.theirs}'),
        ],
      ]);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final engine = widget.engine;
    final names = DiffNames(labels: _labelDefs, catalog: ref.watch(catalogProvider).value);
    final children = <Widget>[];
    switch (c.reason) {
      case 'code_taken':
        final theirs = UnitRecord.fromJson(c.server).unit;
        final canMerge = theirs.kind == UnitKind.individual;
        children.addAll([
          Text('${theirs.code} already exists on the team server.', style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          Text(canMerge
              ? 'Merge to put the teeth recorded here into that individual, or give yours another ID.'
              : 'It is an isolated tooth there. Give yours another ID.'),
          for (final k in _clashes) ...[
            const SizedBox(height: 8),
            Text('${names.label(k.labelId)}: which value?'),
            SelectChips<String>(
              values: [k.targetValue, k.isolatedValue],
              label: (v) => v,
              selected: {if (_resolved[k.labelId] != null) _resolved[k.labelId]!},
              multi: false,
              onChanged: (s) => setState(() {
                if (s.isNotEmpty) _resolved[k.labelId] = s.first;
              }),
            ),
          ],
          const SizedBox(height: 8),
          TextField(
            key: const Key('rename-mine-field'),
            controller: _rename,
            decoration: const InputDecoration(labelText: 'New ID for yours'),
          ),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            if (canMerge)
              FilledButton(
                onPressed: _resolved.length < _clashes.length
                    ? null
                    : () => widget.run(() => engine.resolveCodeTaken(c, resolved: _resolved)),
                child: const Text('Merge into it'),
              ),
            OutlinedButton(
              onPressed: () {
                final code = _rename.text.trim();
                if (code.isEmpty) return;
                widget.run(() => engine.resolveCodeTaken(c, renameTo: code));
              },
              child: const Text('Rename mine'),
            ),
          ]),
        ]);
      case 'has_teeth':
        children.addAll([
          Text(conflictHeadline(c, name: _mine?.code ?? 'this individual'), style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            FilledButton(
                onPressed: () => widget.run(() => engine.resolve(c, keepMine: false)),
                child: const Text('Keep it with those teeth')),
            OutlinedButton(
                onPressed: () => widget.run(() => engine.resolve(c, keepMine: true)),
                child: const Text('Delete it and all its teeth')),
          ]),
        ]);
      case 'deleted':
        children.addAll([
          Text(conflictHeadline(c, name: _mine?.code ?? 'This individual', newTeeth: _newTeeth),
              style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            FilledButton(onPressed: () => widget.run(() => engine.resolve(c, keepMine: true)), child: const Text('Keep it')),
            OutlinedButton(
                onPressed: () => widget.run(() => engine.resolve(c, keepMine: false)), child: const Text('Delete it')),
          ]),
        ]);
      default:
        final String title;
        final Widget diff;
        final deleted = c.server['deleted'] == true;
        if (c.kind == 'unit') {
          final theirs = UnitRecord.fromJson(c.server).unit;
          title = conflictHeadline(c, name: theirs.code, newTeeth: _newTeeth);
          diff = _mine == null ? const SizedBox() : _versions(unitDiff(_mine!, theirs, names));
        } else {
          final theirs = ToothRecord.fromJson(c.server).tooth;
          title = conflictHeadline(c, name: '${_mine?.code ?? ''} ${theirs.label} ${theirs.side.name}'.trim());
          diff = _mineTooth == null
              ? const SizedBox()
              : _versions(toothDiff(_mineTooth!, theirs, names, unitCode: (id) => _codes[id]));
        }
        children.addAll([
          Text(title, style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          if (!deleted && _loaded) diff,
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            FilledButton(onPressed: () => widget.run(() => engine.resolve(c, keepMine: true)), child: const Text('Keep mine')),
            OutlinedButton(
                onPressed: () => widget.run(() => engine.resolve(c, keepMine: false)),
                child: Text(deleted ? 'Delete it' : 'Keep theirs')),
          ]),
        ]);
    }
    return Card.outlined(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children)),
    );
  }
}
