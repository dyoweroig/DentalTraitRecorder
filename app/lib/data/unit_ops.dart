import '../catalog/teeth.dart';
import 'local_store.dart';
import 'model.dart';

/// An individual label whose value differs between an isolated tooth and the individual it joins.
class LabelConflict {
  const LabelConflict(this.labelId, this.isolatedValue, this.targetValue);
  final String labelId;
  final String isolatedValue;
  final String targetValue;
}

extension UnitOps on LocalStore {
  Future<Unit> _unit(String id) async => (await unitById(id)) ?? (throw StateError('No unit $id'));

  /// Changes the ID (or inventory number); throws [DuplicateUnitCode] if another unit has it.
  Future<void> renameUnit(String unitId, String newCode) async =>
      saveUnit((await _unit(unitId)).copyWith(code: newCode.trim()));

  Future<List<LabelConflict>> reassignConflicts(String isolatedUnitId, String targetUnitId) =>
      mergeConflicts(isolatedUnitId, targetUnitId);

  /// Moves an isolated tooth into an individual; see [mergeUnits].
  Future<void> reassignTooth(String isolatedUnitId, String targetUnitId,
          {Map<String, String> resolved = const {}}) =>
      mergeUnits(isolatedUnitId, targetUnitId, resolved: resolved);

  /// Labels of [fromUnitId] whose value differs from the one [intoUnitId] already has.
  Future<List<LabelConflict>> mergeConflicts(String fromUnitId, String intoUnitId) async {
    final from = await _unit(fromUnitId);
    final into = await _unit(intoUnitId);
    return [
      for (final e in from.labels.entries)
        if (e.value.isNotEmpty && (into.labels[e.key] ?? '').isNotEmpty && into.labels[e.key] != e.value)
          LabelConflict(e.key, e.value, into.labels[e.key]!),
    ];
  }

  /// Moves every tooth of [fromUnitId] into the individual [intoUnitId]. A tooth from an isolated unit keeps
  /// its inventory number. Labels fill the individual's empty ones and [resolved] settles clashes;
  /// individual-level scores fill only the ones it lacks; absent teeth are joined. The source unit goes away
  /// (discarded if the team server never saw it).
  Future<void> mergeUnits(String fromUnitId, String intoUnitId, {Map<String, String> resolved = const {}}) async {
    final from = await _unit(fromUnitId);
    final into = await _unit(intoUnitId);
    if (into.kind != UnitKind.individual || from.id == into.id) {
      throw ArgumentError('Teeth can only be merged into another individual');
    }
    final labels = {...into.labels};
    from.labels.forEach((k, v) {
      if (v.isNotEmpty && (labels[k] ?? '').isEmpty) labels[k] = v;
    });
    labels.addAll(resolved);
    final scores = {...from.scores, ...into.scores};
    final absent = [...into.absent, for (final a in from.absent) if (!into.absent.contains(a)) a];
    final neverUploaded = isTeam && await baseVersion('unit', from.id) == 0;
    await db.transaction(() async {
      for (final t in await teethOf(from.id)) {
        await saveTooth(t.copyWith(
            unitId: into.id,
            inventoryNo: from.kind == UnitKind.isolated ? (t.inventoryNo ?? from.code) : t.inventoryNo));
      }
      // The source goes first: in a team project it may hold the same code as the target.
      neverUploaded ? await discardUnit(from.id) : await deleteUnit(from.id);
      await saveUnit(into.copyWith(labels: labels, scores: scores, absent: absent));
    });
  }

  /// Turns a tooth that came from an isolated unit back into one, under its inventory number.
  Future<Unit> splitOut(String toothId) async {
    final t = (await allTeeth()).firstWhere((x) => x.id == toothId);
    final inv = t.inventoryNo;
    if (inv == null || inv.isEmpty) throw StateError('This tooth has no inventory number');
    final from = await _unit(t.unitId);
    return db.transaction(() async {
      final unit = await addUnit(UnitKind.isolated, inv, labels: from.labels);
      await saveTooth(t.copyWith(unitId: unit.id));
      return unit;
    });
  }

  /// Another live tooth of the same unit with the same dentition, jaw, side and type, all known.
  Future<Tooth?> duplicateOf(Tooth draft) async {
    if (draft.jaw == Jaw.unknown || draft.side == Side.unknown) return null;
    for (final t in await teethOf(draft.unitId)) {
      if (t.id != draft.id &&
          t.dentition == draft.dentition &&
          t.jaw == draft.jaw &&
          t.side == draft.side &&
          t.type == draft.type) {
        return t;
      }
    }
    return null;
  }
}
