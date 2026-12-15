import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../help/help_button.dart';
import '../../help/help_content.dart';
import '../../help/tips.dart';
import '../../catalog/catalog.dart';
import '../../catalog/teeth.dart';
import '../../data/local_store.dart';
import '../../data/model.dart';
import '../../state/writer.dart';
import '../../data/unit_ops.dart';
import '../../state/providers.dart';
import 'label_fields.dart';
import 'tooth_step.dart';
import 'traits_step.dart';
import 'unit_step.dart';

/// Records one tooth: whose it is, which tooth, and its trait grades.
class EntryScreen extends ConsumerStatefulWidget {
  const EntryScreen({super.key, this.unit, this.tooth}) : assert(tooth == null || unit != null);

  /// Opened from a unit's sheet: the tooth belongs to this unit.
  final Unit? unit;

  /// A saved tooth to edit (with its [unit]).
  final Tooth? tooth;

  @override
  ConsumerState<EntryScreen> createState() => _EntryScreenState();
}

class _EntryScreenState extends ConsumerState<EntryScreen> {
  late final LocalStore _store = ref.read(storeProvider)!;
  final _code = TextEditingController();

  List<LabelDef> _defs = const [];
  List<Unit> _individuals = const [];
  bool _loaded = false;

  Unit? _fixed;
  UnitMode? _mode;
  String _search = '';
  Unit? _selected;
  Map<String, String> _unitLabels = {};

  Dentition _dentition = Dentition.permanent;
  Jaw? _jaw;
  Side? _side;
  ToothType? _type;
  Map<String, String> _toothLabels = {};
  Map<String, Object> _scores = {};
  int _round = 0;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _fixed = widget.unit;
    _unitLabels = {...?widget.unit?.labels};
    final t = widget.tooth;
    if (t != null) {
      _dentition = t.dentition;
      _jaw = t.jaw;
      _side = t.side;
      _type = t.type;
      _toothLabels = {...t.labels};
      _scores = {...t.scores};
    }
    _load();
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final defs = await _store.labels();
    final units = await _store.units();
    if (!mounted) return;
    setState(() {
      _defs = defs;
      _individuals = units.where((u) => u.kind == UnitKind.individual).toList()
        ..sort((a, b) => a.code.compareTo(b.code));
      _loaded = true;
    });
  }

  List<LabelDef> get _individualDefs => _defs.where((d) => d.level == LabelLevel.individual).toList();
  List<LabelDef> get _toothDefs => _defs.where((d) => d.level == LabelLevel.tooth).toList();

  Unit? get _chosenUnit => _fixed ?? (_mode == UnitMode.existing ? _selected : null);

  /// Unit labels shown in step 1.
  List<LabelDef> get _unitDefs {
    final u = _chosenUnit;
    if (u == null) return _mode == null || _mode == UnitMode.existing ? const [] : _individualDefs;
    return _individualDefs.where((d) => d.required && (u.labels[d.id] ?? '').trim().isEmpty).toList();
  }

  bool get _isolated =>
      _fixed?.kind == UnitKind.isolated || (_fixed == null && _mode == UnitMode.isolated);

  String get _unitCode => _chosenUnit?.code ?? _code.text.trim();

  bool get _toothReady => _jaw != null && _side != null && _type != null;

  List<Trait> _traits(Catalog c) => !_toothReady
      ? const []
      : c
          .traitsFor(_dentition, _jaw!, _type!)
          .where((t) => t.level == TraitLevel.tooth && _store.isActive(t.id))
          .toList();

  void _message(String text) =>
      ScaffoldMessenger.of(context)..hideCurrentSnackBar()..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _save(Catalog c, {required bool next}) async {
    if (_saving) return;
    final missingUnit = _fixed == null && _mode == null;
    if (missingUnit) return _message('Choose whose tooth this is.');
    if (_fixed == null && _mode == UnitMode.existing && _selected == null) return _message('Choose an individual.');
    if (_chosenUnit == null && _code.text.trim().isEmpty) {
      return _message(_mode == UnitMode.isolated ? 'Enter the inventory number.' : 'Enter the individual ID.');
    }
    if (!_toothReady) return _message('Choose jaw, side and tooth.');
    final missing = [...missingRequired(_unitDefs, _unitLabels), ...missingRequired(_toothDefs, _toothLabels)];
    if (missing.isNotEmpty) return _message('Fill in: ${missing.join(', ')}');

    // Every trait of this tooth, active or not: a trait switched off keeps the score it already has.
    final applicable = {
      for (final t in c.traitsFor(_dentition, _jaw!, _type!))
        if (t.level == TraitLevel.tooth) t.id,
    };
    final editing = widget.tooth;
    final draft = Tooth(
      id: editing?.id ?? '',
      unitId: _chosenUnit?.id ?? '',
      dentition: _dentition,
      jaw: _jaw!,
      side: _side!,
      type: _type!,
      inventoryNo: editing != null ? editing.inventoryNo : (_isolated ? _unitCode : null),
      labels: _toothLabels,
      scores: {for (final e in _scores.entries) if (applicable.contains(e.key)) e.key: e.value},
    );

    setState(() => _saving = true);
    try {
      final chosen = _chosenUnit;
      if (chosen != null) {
        final dup = await _store.duplicateOf(draft.copyWith(unitId: chosen.id));
        if (dup != null && mounted) {
          final ok = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              content: Text('This individual already has a ${draft.label} ${draft.side.name}. Save anyway?'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save anyway')),
              ],
            ),
          );
          if (ok != true) return;
        }
      }
      // One write: on a phone it needs the server, and it reaches it as a whole.
      Future<Unit> write() async {
        var unit = chosen;
        if (unit != null) {
          final merged = {...unit.labels, ..._unitLabels};
          if (merged.length != unit.labels.length || merged.entries.any((e) => unit!.labels[e.key] != e.value)) {
            unit = unit.copyWith(labels: merged);
            await _store.saveUnit(unit);
          }
        } else {
          unit = await _store.addUnit(_isolated ? UnitKind.isolated : UnitKind.individual, _code.text.trim(),
              labels: _unitLabels);
        }
        if (editing != null) {
          await _store.saveTooth(draft.copyWith(unitId: unit.id));
        } else {
          await _store.addTooth(draft.copyWith(unitId: unit.id));
        }
        return unit;
      }

      if (!mounted) return;
      final Unit? unit;
      try {
        unit = await guardedWrite(context, ref, write,
            done: (u) => 'Saved ${draft.label} ${draft.side.name} of ${u.code}');
      } on DuplicateUnitCode catch (e) {
        _message('The ID ${e.code} is already used.');
        return;
      }
      if (unit == null || !mounted) return;
      final saved = unit;
      if (next) {
        setState(() {
          _fixed = saved;
          _unitLabels = {...saved.labels};
          _jaw = null;
          _side = null;
          _type = null;
          _toothLabels = {};
          _scores = {};
          _round++;
        });
      } else {
        Navigator.of(context).maybePop();
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider).value;
    if (catalog == null || !_loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final traits = _traits(catalog);

    final unitStep = UnitStep(
      fixed: _fixed,
      canChange: widget.unit == null,
      mode: _mode,
      codeController: _code,
      search: _search,
      individuals: _individuals,
      selected: _selected,
      labelDefs: _unitDefs,
      labels: _unitLabels,
      onMode: (m) => setState(() {
        _mode = m;
        _selected = null;
        _unitLabels = {};
      }),
      onCode: (_) => setState(() {}),
      onSearch: (s) => setState(() => _search = s),
      onSelect: (u) => setState(() {
        _selected = u;
        _unitLabels = {...u.labels};
      }),
      onLabels: (l) => setState(() => _unitLabels = l),
      onChangeUnit: () => setState(() {
        _fixed = null;
        _unitLabels = {};
        _load();
      }),
    );
    final toothStep = ToothStep(
      dentition: _dentition,
      jaw: _jaw,
      side: _side,
      type: _type,
      labelDefs: _toothDefs,
      labels: _toothLabels,
      round: _round,
      onDentition: (d) => setState(() {
        if (d != _dentition) _type = null;
        _dentition = d;
      }),
      onJaw: (j) => setState(() => _jaw = j),
      onSide: (s) => setState(() => _side = s),
      onType: (t) => setState(() => _type = t),
      onLabels: (l) => setState(() => _toothLabels = l),
    );
    final traitsStep = TraitsStep(
      catalog: catalog,
      traits: traits,
      ready: _toothReady,
      dentition: _dentition,
      jaw: _jaw,
      scores: _scores,
      onScore: (id, v) => setState(() {
        _scores = {..._scores};
        if (v == null) {
          _scores.remove(id);
        } else {
          _scores[id] = v;
        }
      }),
      onNoneObservable: () => setState(() {
        _scores = {..._scores, for (final t in traits) if (!_scores.containsKey(t.id)) t.id: notObservable};
      }),
    );

    const pad = EdgeInsets.all(16);
    final code = _unitCode;
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.tooth != null
              ? 'Edit ${widget.tooth!.label} ${widget.tooth!.side.name} of ${_fixed!.code}'
              : _fixed == null
                  ? 'New tooth'
                  : 'Add tooth to ${_fixed!.code}'),
          actions: const [HelpButton(HelpTopic.entry)]),
      body: TipHost(topic: HelpTopic.entry, child: LayoutBuilder(builder: (context, box) {
        if (box.maxWidth >= 900) {
          return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              flex: 2,
              child: SingleChildScrollView(
                padding: pad,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                    children: [unitStep, const Divider(height: 32), toothStep]),
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(flex: 3, child: SingleChildScrollView(padding: pad, child: traitsStep)),
          ]);
        }
        return SingleChildScrollView(
          padding: pad,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            unitStep,
            const Divider(height: 32),
            toothStep,
            const Divider(height: 32),
            traitsStep,
          ]),
        );
      })),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Wrap(alignment: WrapAlignment.end, spacing: 12, runSpacing: 8, children: [
            if (!_isolated && code.isNotEmpty && widget.tooth == null)
              OutlinedButton(
                key: const Key('save-next'),
                onPressed: _saving ? null : () => _save(catalog, next: true),
                child: Text('Save & next tooth of $code'),
              ),
            FilledButton(
              key: const Key('save'),
              onPressed: _saving ? null : () => _save(catalog, next: false),
              child: const Text('Save'),
            ),
          ]),
        ),
      ),
    );
  }
}
