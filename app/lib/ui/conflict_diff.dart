import '../catalog/catalog.dart';
import '../data/model.dart';

/// One field in which this device and the team server differ.
typedef FieldDiff = ({String name, String mine, String theirs});

/// Turns label and trait ids into the names shown in the forms. An unknown id is shown as it is.
class DiffNames {
  DiffNames({List<LabelDef> labels = const [], this.catalog}) : _labels = {for (final l in labels) l.id: l.name};

  final Map<String, String> _labels;
  final Catalog? catalog;

  String label(String id) => _labels[id] ?? id;

  String trait(String id) => _trait(id)?.name ?? id;

  String score(String traitId, Object? v) {
    if (v == null) return 'not scored';
    if (v == notObservable) return 'not observable';
    return (v is int ? _trait(traitId)?.gradeFor(v)?.label : null) ?? '$v';
  }

  Trait? _trait(String id) {
    for (final t in catalog?.traits ?? const <Trait>[]) {
      if (t.id == id) return t;
    }
    return null;
  }
}

/// Every field that differs between two versions of a tooth. [unitCode] gives the ID of a unit kept here.
List<FieldDiff> toothDiff(Tooth mine, Tooth theirs, DiffNames names, {String? Function(String unitId)? unitCode}) {
  String unit(String id) => unitCode?.call(id) ?? 'another unit';
  return [
    if (mine.unitId != theirs.unitId) (name: 'Belongs to', mine: unit(mine.unitId), theirs: unit(theirs.unitId)),
    ..._field('Dentition', mine.dentition.name, theirs.dentition.name),
    ..._field('Jaw', mine.jaw.name, theirs.jaw.name),
    ..._field('Side', mine.side.name, theirs.side.name),
    ..._field('Tooth type', mine.type.label, theirs.type.label),
    ..._field('Inventory number', _text(mine.inventoryNo), _text(theirs.inventoryNo)),
    ..._labels(mine.labels, theirs.labels, names),
    ..._scores(mine.scores, theirs.scores, names),
  ];
}

/// Every field that differs between two versions of an individual or isolated tooth.
List<FieldDiff> unitDiff(Unit mine, Unit theirs, DiffNames names) => [
      ..._field('Kind', _kind(mine.kind), _kind(theirs.kind)),
      ..._field('ID', mine.code, theirs.code),
      ..._labels(mine.labels, theirs.labels, names),
      ..._scores(mine.scores, theirs.scores, names),
      ..._field('Congenitally absent', _absent(mine.absent), _absent(theirs.absent)),
    ];

List<FieldDiff> _field(String name, String mine, String theirs) =>
    mine == theirs ? const [] : [(name: name, mine: mine, theirs: theirs)];

List<FieldDiff> _labels(Map<String, String> mine, Map<String, String> theirs, DiffNames names) => [
      for (final id in {...mine.keys, ...theirs.keys}) ..._field(names.label(id), _text(mine[id]), _text(theirs[id])),
    ];

List<FieldDiff> _scores(Map<String, Object> mine, Map<String, Object> theirs, DiffNames names) => [
      for (final id in {...mine.keys, ...theirs.keys})
        ..._field(names.trait(id), names.score(id, mine[id]), names.score(id, theirs[id])),
    ];

String _text(String? v) => v == null || v.isEmpty ? 'empty' : v;

String _kind(UnitKind k) => k == UnitKind.individual ? 'individual' : 'isolated tooth';

String _absent(List<AbsentTooth> l) => l.isEmpty ? 'none' : ([for (final a in l) a.label]..sort()).join(', ');
