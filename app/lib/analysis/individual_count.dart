import '../catalog/catalog.dart';
import '../catalog/teeth.dart';
import '../data/model.dart';

/// An Excel cell value: an int code, 'NA' (not observable) or null (empty).
typedef Cell = Object?;

/// Parses a tooth label such as `UM1` into its jaw and type.
(Jaw, ToothType) parseSlot(String slot) {
  final jaw = slot[0] == 'U' ? Jaw.upper : Jaw.lower;
  final type = ToothType.values.firstWhere((t) => !t.deciduous && t.label == slot.substring(1));
  return (jaw, type);
}

/// Teeth of [teeth] that count for [slot] of trait [t]: permanent, same type, same jaw, or jaw unknown when
/// the trait exists in one jaw only.
Iterable<Tooth> teethForSlot(Catalog c, Trait t, String slot, Iterable<Tooth> teeth) {
  final (jaw, type) = parseSlot(slot);
  final unknownOk = !c.bothJaws(t);
  return teeth.where((x) =>
      x.dentition == Dentition.permanent && x.type == type && (x.jaw == jaw || (unknownOk && x.jaw == Jaw.unknown)));
}

Cell _combine(Trait t, Iterable<Tooth> teeth) {
  final scored = [for (final x in teeth) if (x.scores.containsKey(t.id)) x];
  if (scored.isEmpty) return null;
  if (t.nominal) {
    for (final side in [Side.right, Side.left, Side.unknown]) {
      for (final x in scored) {
        final v = x.scores[t.id];
        if (x.side == side && v is int) return v;
      }
    }
  } else {
    final codes = [for (final x in scored) if (x.scores[t.id] is int) x.scores[t.id] as int];
    if (codes.isNotEmpty) return codes.reduce((a, b) => a > b ? a : b);
  }
  return 'NA';
}

Cell _unitCell(Object? v) => v == null ? null : (v is int ? v : 'NA');

/// Individual count: one value per trait × tooth slot (`'UM1 carabelli'`) and per individual-level trait
/// (`'palatine_torus'`).
Map<String, Cell> individualRow(Catalog c, Unit u, List<Tooth> teeth) {
  final row = <String, Cell>{};
  for (final t in c.traits) {
    if (t.level == TraitLevel.individual) {
      row[t.id] = _unitCell(u.scores[t.id]);
      continue;
    }
    for (final slot in t.applies) {
      row['$slot ${t.id}'] = _combine(t, teethForSlot(c, t, slot, teeth));
    }
  }
  return row;
}

/// Simplified lingual cusp count from the plaque grade: 0–1 → 1, 2–7 → 2, 8–9 → 3.
int lingualCuspCount(int plaque) => plaque <= 1 ? 1 : (plaque <= 7 ? 2 : 3);
