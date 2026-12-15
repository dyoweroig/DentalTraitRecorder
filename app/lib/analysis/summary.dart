import '../catalog/catalog.dart';
import '../data/model.dart';
import 'individual_count.dart';

class TraitSummary {
  TraitSummary(this.traitId, this.tooth);

  final String traitId;

  /// Tooth label (`UM1`), or `—` for traits scored on the individual.
  final String tooth;
  int n = 0;
  final Map<int, int> byCode = {};

  void add(int code) {
    n++;
    byCode[code] = (byCode[code] ?? 0) + 1;
  }
}

class ProjectSummary {
  ProjectSummary({
    required this.teeth,
    required this.individuals,
    required this.isolated,
    required this.teethWithScore,
    required this.perTooth,
    required this.perIndividual,
  });

  final int teeth;
  final int individuals;
  final int isolated;

  /// Teeth with at least one trait scored with a grade (not "not observable").
  final int teethWithScore;
  final List<TraitSummary> perTooth;
  final List<TraitSummary> perIndividual;
}

ProjectSummary summarize(Catalog c, List<Unit> units, List<Tooth> teeth) {
  final individuals = units.where((u) => u.kind == UnitKind.individual).toList();
  final perTooth = <TraitSummary>[];
  final perIndividual = <TraitSummary>[];
  final byUnit = <String, List<Tooth>>{};
  for (final t in teeth) {
    byUnit.putIfAbsent(t.unitId, () => []).add(t);
  }
  final rows = [for (final u in individuals) individualRow(c, u, byUnit[u.id] ?? const [])];

  for (final t in c.traits) {
    if (t.level == TraitLevel.individual) {
      final s = TraitSummary(t.id, '—');
      for (final r in rows) {
        if (r[t.id] case final int v) s.add(v);
      }
      perIndividual.add(s);
      continue;
    }
    for (final slot in t.applies) {
      final st = TraitSummary(t.id, slot);
      for (final x in teethForSlot(c, t, slot, teeth)) {
        if (x.scores[t.id] case final int v) st.add(v);
      }
      perTooth.add(st);
      final si = TraitSummary(t.id, slot);
      for (final r in rows) {
        if (r['$slot ${t.id}'] case final int v) si.add(v);
      }
      perIndividual.add(si);
    }
  }
  return ProjectSummary(
    teeth: teeth.length,
    individuals: individuals.length,
    isolated: units.length - individuals.length,
    teethWithScore: teeth.where((t) => t.scores.values.any((v) => v is int)).length,
    perTooth: perTooth,
    perIndividual: perIndividual,
  );
}
