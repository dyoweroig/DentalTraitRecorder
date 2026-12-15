import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../help/help_button.dart';
import '../help/help_content.dart';
import '../help/tips.dart';
import '../catalog/catalog.dart';
import '../catalog/teeth.dart';
import '../data/local_store.dart';
import '../data/model.dart';
import '../data/unit_ops.dart';
import '../state/cloud_providers.dart';
import '../state/writer.dart';
import 'entry/entry_screen.dart';
import 'entry/label_fields.dart';
import 'entry/trait_row.dart';
import 'widgets/select_chips.dart';
import 'widgets/store_builder.dart';

typedef _SheetData = ({Unit? unit, List<Tooth> teeth, List<LabelDef> labels});

/// Runs a change to the project (through the sync engine in a team project); null when it did not go through.
typedef Writer = Future<T?> Function<T>(Future<T> Function() change, {String Function(T result)? done});

/// One individual or isolated tooth: its labels, individual-level traits, absent teeth and teeth.
class UnitSheet extends ConsumerWidget {
  const UnitSheet({super.key, required this.unitId});

  final String unitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogProvider).value;
    final access = ref.watch(editAccessProvider).value;
    Future<T?> write<T>(Future<T> Function() change, {String Function(T result)? done}) =>
        guardedWrite<T>(context, ref, change, done: done);
    return StoreBuilder<_SheetData>(
      load: (s) async => (
        unit: await s.unitById(unitId),
        teeth: await s.teethOf(unitId),
        labels: (await s.labels()).where((l) => l.level == LabelLevel.individual).toList(),
      ),
      builder: (context, store, d) {
        final u = d.unit;
        if (u == null || catalog == null) {
          return Scaffold(appBar: AppBar(), body: const Center(child: Text('This unit no longer exists.')));
        }
        return _Sheet(
            store: store, catalog: catalog, unit: u, teeth: d.teeth, labels: d.labels, 
            // Until the role is known, a team project is read-only.
            canEdit: access?.entries ?? !store.isTeam,
            write: write);
      },
    );
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet({
    required this.store,
    required this.catalog,
    required this.unit,
    required this.teeth,
    required this.labels,
    required this.canEdit,
    required this.write,
  });

  final LocalStore store;
  final Catalog catalog;
  final Unit unit;
  final List<Tooth> teeth;
  final List<LabelDef> labels;
  final bool canEdit;
  final Writer write;

  bool get _individual => unit.kind == UnitKind.individual;

  void _message(BuildContext context, String text) =>
      ScaffoldMessenger.of(context)..hideCurrentSnackBar()..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _rename(BuildContext context) async {
    await showDialog<void>(context: context, builder: (_) => _RenameDialog(store: store, unit: unit, write: write));
  }

  Future<void> _delete(BuildContext context) async {
    final n = teeth.length;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text('Delete ${unit.code} and its $n ${n == 1 ? 'tooth' : 'teeth'}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;
    if (await write(() async => store.deleteUnit(unit.id).then((_) => true)) != true) return;
    if (context.mounted) Navigator.of(context).maybePop();
  }

  Future<void> _moveInto(BuildContext context) async {
    final individuals = (await store.units()).where((u) => u.kind == UnitKind.individual).toList()
      ..sort((a, b) => a.code.compareTo(b.code));
    if (!context.mounted) return;
    final moved = await showDialog<bool>(
      context: context,
      builder: (_) =>
          _MoveDialog(store: store, isolated: unit, individuals: individuals, labels: labels, write: write),
    );
    if (moved == true && context.mounted) Navigator.of(context).maybePop();
  }

  Future<void> _splitOut(BuildContext context, Tooth t) async {
    try {
      await write(() => store.splitOut(t.id),
          done: (iso) => '${t.label} ${t.side.name} is now the isolated tooth ${iso.code}.');
    } on DuplicateUnitCode catch (e) {
      if (context.mounted) _message(context, 'The ID ${e.code} is already used.');
    }
  }

  Future<void> _deleteTooth(BuildContext context, Tooth t) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text('Delete ${t.label} ${t.side.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) await write(() => store.deleteTooth(t.id));
  }

  Future<void> _addAbsent(BuildContext context) async {
    final a = await showDialog<AbsentTooth>(context: context, builder: (_) => const _AbsentDialog());
    if (a == null || unit.absent.contains(a)) return;
    await write(() => store.saveUnit(unit.copyWith(absent: [...unit.absent, a])));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final traits = catalog.individualTraits.where((t) => store.isActive(t.id)).toList();
    Widget section(String title) => Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 8),
          child: Text(title, style: theme.textTheme.titleMedium),
        );
    return Scaffold(
      appBar: AppBar(title: Text(unit.code), actions: const [HelpButton(HelpTopic.unit)]),
      floatingActionButton: !canEdit || (!_individual && teeth.isNotEmpty)
          ? null
          : FloatingActionButton.extended(
              onPressed: () =>
                  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => EntryScreen(unit: unit))),
              icon: const Icon(Icons.add),
              label: const Text('Add tooth'),
            ),
      body: TipHost(topic: HelpTopic.unit, child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_individual ? 'Individual' : 'Isolated tooth', style: theme.textTheme.bodySmall),
          const SizedBox(height: 8),
          if (canEdit) Wrap(spacing: 8, runSpacing: 8, children: [
            OutlinedButton.icon(
                onPressed: () => _rename(context), icon: const Icon(Icons.edit_outlined), label: const Text('Rename')),
            if (!_individual)
              OutlinedButton.icon(
                  onPressed: () => _moveInto(context),
                  icon: const Icon(Icons.move_down),
                  label: const Text('Move into an individual…')),
            OutlinedButton.icon(
                onPressed: () => _delete(context), icon: const Icon(Icons.delete_outline), label: const Text('Delete')),
          ]),
          if (labels.isNotEmpty) ...[
            section('Labels'),
            IgnorePointer(
              ignoring: !canEdit,
              child: LabelFields(
                key: ValueKey('unit-labels-${unit.id}'),
                defs: labels,
                values: unit.labels,
                onChanged: (v) => write(() => store.saveUnit(unit.copyWith(labels: v))),
              ),
            ),
          ],
          if (_individual && traits.isNotEmpty) ...[
            section('Traits scored on the individual'),
            for (final t in traits)
              IgnorePointer(ignoring: !canEdit, child: TraitRow(
                trait: t,
                value: unit.scores[t.id],
                onChanged: (v) {
                  final scores = {...unit.scores};
                  if (v == null) {
                    scores.remove(t.id);
                  } else {
                    scores[t.id] = v;
                  }
                  write(() => store.saveUnit(unit.copyWith(scores: scores)));
                },
              )),
          ],
          if (_individual) ...[
            section('Congenitally absent'),
            Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
              for (final a in unit.absent)
                InputChip(
                  label: Text(a.label),
                  onDeleted: !canEdit
                      ? null
                      : () => write(() => store.saveUnit(unit.copyWith(absent: [...unit.absent]..remove(a)))),
                ),
              if (canEdit) TextButton.icon(
                key: const Key('add-absent'),
                onPressed: () => _addAbsent(context),
                icon: const Icon(Icons.add),
                label: const Text('Add'),
              ),
            ]),
          ],
          section('Teeth'),
          if (teeth.isEmpty) Text('No teeth yet.', style: theme.textTheme.bodySmall),
          for (final t in teeth)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text('${t.label} ${t.side.name}'),
                subtitle: Text([
                  if (t.dentition == Dentition.deciduous) 'deciduous',
                  '${t.scores.values.whereType<int>().length} scored',
                  if (t.inventoryNo != null) 'inv. ${t.inventoryNo}',
                ].join(' · ')),
                onTap: !canEdit
                    ? null
                    : () => Navigator.of(context)
                        .push(MaterialPageRoute<void>(builder: (_) => EntryScreen(unit: unit, tooth: t))),
                trailing: !canEdit ? null : PopupMenuButton<String>(
                  onSelected: (v) => v == 'split' ? _splitOut(context, t) : _deleteTooth(context, t),
                  itemBuilder: (_) => [
                    if (_individual && (t.inventoryNo ?? '').isNotEmpty)
                      const PopupMenuItem(value: 'split', child: Text('Split out as isolated tooth')),
                    const PopupMenuItem(value: 'delete', child: Text('Delete tooth')),
                  ],
                ),
              ),
            ),
        ]),
      )),
    );
  }
}

class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.store, required this.unit, required this.write});
  final LocalStore store;
  final Unit unit;
  final Writer write;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _ctrl = TextEditingController(text: widget.unit.code);
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _ok() async {
    final code = _ctrl.text.trim();
    if (code.isEmpty) return setState(() => _error = 'Enter an ID');
    try {
      if (await widget.write(() async => widget.store.renameUnit(widget.unit.id, code).then((_) => true)) != true) {
        return;
      }
      if (mounted) Navigator.pop(context);
    } on DuplicateUnitCode {
      setState(() => _error = 'ID already used');
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Rename'),
        content: TextField(
          key: const Key('rename-field'),
          controller: _ctrl,
          autofocus: true,
          decoration: InputDecoration(
              labelText: widget.unit.kind == UnitKind.individual ? 'Individual ID' : 'Inventory no.',
              errorText: _error),
          onSubmitted: (_) => _ok(),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(key: const Key('rename-ok'), onPressed: _ok, child: const Text('Rename')),
        ],
      );
}

class _AbsentDialog extends StatefulWidget {
  const _AbsentDialog();

  @override
  State<_AbsentDialog> createState() => _AbsentDialogState();
}

class _AbsentDialogState extends State<_AbsentDialog> {
  Jaw? _jaw;
  Side? _side;
  ToothType? _type;

  static String _cap(String s) => s[0].toUpperCase() + s.substring(1);

  Widget _row<T>(String title, List<T> values, String Function(T) label, T? v, ValueChanged<T> on, String k) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title),
          const SizedBox(height: 6),
          SelectChips<T>(
            values: values,
            label: label,
            selected: {?v},
            multi: false,
            keyPrefix: k,
            onChanged: (s) {
              if (s.isNotEmpty) setState(() => on(s.first));
            },
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Congenitally absent tooth'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            _row<Jaw>('Jaw', const [Jaw.upper, Jaw.lower], (j) => _cap(j.name), _jaw, (j) => _jaw = j, 'absent-jaw'),
            _row<Side>(
                'Side', const [Side.right, Side.left], (s) => _cap(s.name), _side, (s) => _side = s, 'absent-side'),
            _row<ToothType>('Tooth type', ToothType.of(Dentition.permanent), (t) => t.label, _type, (t) => _type = t,
                'absent-type'),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            key: const Key('absent-ok'),
            onPressed: _jaw == null || _side == null || _type == null
                ? null
                : () => Navigator.pop(context, AbsentTooth(_jaw!, _side!, _type!)),
            child: const Text('Add'),
          ),
        ],
      );
}

class _MoveDialog extends StatefulWidget {
  const _MoveDialog(
      {required this.store, required this.isolated, required this.individuals, required this.labels, required this.write});
  final LocalStore store;
  final Unit isolated;
  final List<Unit> individuals;
  final List<LabelDef> labels;
  final Writer write;

  @override
  State<_MoveDialog> createState() => _MoveDialogState();
}

class _MoveDialogState extends State<_MoveDialog> {
  String _query = '';
  Unit? _target;
  List<LabelConflict> _conflicts = const [];
  final Map<String, String> _resolved = {};

  String _name(String labelId) => widget.labels.where((l) => l.id == labelId).firstOrNull?.name ?? labelId;

  Future<void> _choose(Unit u) async {
    final c = await widget.store.reassignConflicts(widget.isolated.id, u.id);
    setState(() {
      _target = u;
      _conflicts = c;
      _resolved.clear();
    });
  }

  /// Asks when the individual already has this very tooth.
  Future<bool> _confirmDuplicate() async {
    for (final t in await widget.store.teethOf(widget.isolated.id)) {
      if (await widget.store.duplicateOf(t.copyWith(unitId: _target!.id)) == null) continue;
      if (!mounted) return false;
      return await showDialog<bool>(
            context: context,
            builder: (d) => AlertDialog(
              content: Text('${_target!.code} already has a ${t.label} ${t.side.name}. Move it anyway?'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Cancel')),
                FilledButton(onPressed: () => Navigator.pop(d, true), child: const Text('Move anyway')),
              ],
            ),
          ) ??
          false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final matches = widget.individuals.where((u) => u.code.toLowerCase().contains(q)).take(30).toList();
    final ready = _target != null && _conflicts.every((c) => _resolved.containsKey(c.labelId));
    return AlertDialog(
      title: Text('Move ${widget.isolated.code} into an individual'),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            TextField(
              decoration: const InputDecoration(labelText: 'Search individuals', prefixIcon: Icon(Icons.search)),
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: 8),
            if (widget.individuals.isEmpty) const Text('No individuals yet.'),
            SelectChips<Unit>(
              values: matches,
              label: (u) => u.code,
              selected: {if (_target != null) ...matches.where((u) => u.id == _target!.id)},
              multi: false,
              onChanged: (s) {
                if (s.isNotEmpty) _choose(s.first);
              },
            ),
            for (final c in _conflicts) ...[
              const SizedBox(height: 16),
              Text('${_name(c.labelId)} differs. Keep:'),
              const SizedBox(height: 6),
              SelectChips<String>(
                values: [c.targetValue, c.isolatedValue],
                label: (v) => v,
                selected: {if (_resolved[c.labelId] != null) _resolved[c.labelId]!},
                multi: false,
                onChanged: (s) => setState(() {
                  if (s.isNotEmpty) _resolved[c.labelId] = s.first;
                }),
              ),
            ],
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        FilledButton(
          onPressed: !ready
              ? null
              : () async {
                  if (!await _confirmDuplicate()) return;
                  final done = await widget.write(() async =>
                      widget.store.reassignTooth(widget.isolated.id, _target!.id, resolved: _resolved).then((_) => true));
                  if (done == true && context.mounted) Navigator.pop(context, true);
                },
          child: const Text('Move'),
        ),
      ],
    );
  }
}
