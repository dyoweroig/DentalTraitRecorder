import 'dart:io';

import 'package:dental_trait_recorder/catalog/teeth.dart';
import 'package:dental_trait_recorder/data/local_store.dart';
import 'package:dental_trait_recorder/data/model.dart';
import 'package:dental_trait_recorder/data/unit_ops.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory dir;
  late LocalStore s;
  setUp(() async {
    dir = Directory.systemTemp.createTempSync('dtr_ops');
    s = await LocalStore.create(File('${dir.path}/p.sqlite'), name: 'T', observer: 'AE', labels: const [
      LabelDef(id: 'site', name: 'Site', level: LabelLevel.individual),
      LabelDef(id: 'sex', name: 'Sex', level: LabelLevel.individual),
      LabelDef(id: 'period', name: 'Period', level: LabelLevel.individual),
    ]);
  });
  tearDown(() async {
    await s.close();
    dir.deleteSync(recursive: true);
  });

  Tooth tooth(String unitId, {Jaw jaw = Jaw.upper, Side side = Side.right, ToothType type = ToothType.m1}) =>
      Tooth(id: '', unitId: unitId, dentition: Dentition.permanent, jaw: jaw, side: side, type: type);

  test('rename refuses a used ID and keeps the teeth', () async {
    final a = await s.addUnit(UnitKind.individual, 'UE-1');
    await s.addUnit(UnitKind.individual, 'UE-2');
    await s.addTooth(tooth(a.id));
    expect(() => s.renameUnit(a.id, 'ue-2'), throwsA(isA<DuplicateUnitCode>()));
    await s.renameUnit(a.id, 'UE-3');
    final u = await s.unitByCode('UE-3');
    expect(await s.teethOf(u!.id), hasLength(1));
  });

  test('reassign an isolated tooth into an individual', () async {
    final iso = await s.addUnit(UnitKind.isolated, 'D-0231', labels: {'site': 'A', 'sex': 'M', 'period': 'Roman'});
    await s.addTooth(tooth(iso.id));
    final ind = await s.addUnit(UnitKind.individual, 'UE-104', labels: {'site': 'A', 'sex': 'F'});

    final conflicts = await s.reassignConflicts(iso.id, ind.id);
    expect(conflicts.map((c) => (c.labelId, c.isolatedValue, c.targetValue)), [('sex', 'M', 'F')]);

    await s.reassignTooth(iso.id, ind.id, resolved: {'sex': 'F'});
    final teeth = await s.teethOf(ind.id);
    expect(teeth.single.inventoryNo, 'D-0231');
    final after = await s.unitByCode('UE-104');
    expect(after!.labels, {'site': 'A', 'sex': 'F', 'period': 'Roman'});
    expect(await s.unitByCode('D-0231'), isNull);
  });

  test('split a reassigned tooth back out', () async {
    final iso = await s.addUnit(UnitKind.isolated, 'D-0231');
    await s.addTooth(tooth(iso.id));
    final ind = await s.addUnit(UnitKind.individual, 'UE-104', labels: {'site': 'A'});
    await s.reassignTooth(iso.id, ind.id);
    final t = (await s.teethOf(ind.id)).single;

    final back = await s.splitOut(t.id);
    expect(back.code, 'D-0231');
    expect(back.kind, UnitKind.isolated);
    expect(back.labels, {'site': 'A'});
    expect(await s.teethOf(back.id), hasLength(1));
    expect(await s.teethOf(ind.id), isEmpty);
  });

  test('split out needs an inventory number', () async {
    final ind = await s.addUnit(UnitKind.individual, 'UE-1');
    final t = await s.addTooth(tooth(ind.id));
    expect(() => s.splitOut(t.id), throwsStateError);
  });

  test('duplicate tooth warning', () async {
    final ind = await s.addUnit(UnitKind.individual, 'UE-1');
    await s.addTooth(tooth(ind.id));
    expect(await s.duplicateOf(tooth(ind.id)), isNotNull);
    expect(await s.duplicateOf(tooth(ind.id, side: Side.left)), isNull);
    await s.addTooth(tooth(ind.id, jaw: Jaw.unknown));
    expect(await s.duplicateOf(tooth(ind.id, jaw: Jaw.unknown)), isNull);
  });

  group('merge', () {
    test('an individual merges into another with all its teeth', () async {
      final from = await s.addUnit(UnitKind.individual, 'UE-104 (mine)', labels: {'site': 'A'});
      await s.addTooth(tooth(from.id));
      final into = await s.addUnit(UnitKind.individual, 'UE-104', labels: {'sex': 'F'});
      await s.addTooth(tooth(into.id, jaw: Jaw.lower, side: Side.left));

      expect(await s.mergeConflicts(from.id, into.id), isEmpty);
      await s.mergeUnits(from.id, into.id);

      final teeth = await s.teethOf(into.id);
      expect(teeth.map((t) => t.label).toSet(), {'UM1', 'LM1'});
      expect(teeth.every((t) => t.inventoryNo == null), isTrue);
      expect((await s.unitById(into.id))!.labels, {'site': 'A', 'sex': 'F'});
      expect(await s.unitById(from.id), isNull);
    });

    test('a label clash is reported and settled by the resolution', () async {
      final from = await s.addUnit(UnitKind.individual, 'A', labels: {'sex': 'M'});
      final into = await s.addUnit(UnitKind.individual, 'B', labels: {'sex': 'F'});
      expect((await s.mergeConflicts(from.id, into.id)).map((c) => (c.labelId, c.isolatedValue, c.targetValue)),
          [('sex', 'M', 'F')]);
      await s.mergeUnits(from.id, into.id, resolved: {'sex': 'M'});
      expect((await s.unitById(into.id))!.labels['sex'], 'M');
    });

    test('individual scores fill only what the target lacks, and absent teeth are joined', () async {
      const um3 = AbsentTooth(Jaw.upper, Side.right, ToothType.m3);
      const lm3 = AbsentTooth(Jaw.lower, Side.left, ToothType.m3);
      final from = await s.addUnit(UnitKind.individual, 'A');
      await s.saveUnit(from.copyWith(scores: {'torus_palatinus': 1, 'rocker_jaw': 1}, absent: [um3, lm3]));
      final into = await s.addUnit(UnitKind.individual, 'B');
      await s.saveUnit(into.copyWith(scores: {'torus_palatinus': 2}, absent: [um3]));
      await s.mergeUnits(from.id, into.id);
      final after = (await s.unitById(into.id))!;
      expect(after.scores, {'torus_palatinus': 2, 'rocker_jaw': 1});
      expect(after.absent.toSet(), {um3, lm3});
      expect(after.absent, hasLength(2));
    });

    test('only an individual can receive a merge', () async {
      final from = await s.addUnit(UnitKind.individual, 'A');
      final into = await s.addUnit(UnitKind.isolated, 'D-1');
      expect(() => s.mergeUnits(from.id, into.id), throwsArgumentError);
    });

    test('in a team project a unit never uploaded is discarded, not left as a deletion', () async {
      await s.linkToCloud('p1', 'https://x.supabase.co');
      final from = await s.addUnit(UnitKind.individual, 'A');
      final into = await s.addUnit(UnitKind.individual, 'B');
      await s.mergeUnits(from.id, into.id);
      expect(await s.unitRecord(from.id), isNull);
      expect((await s.pendingUnits()).map((r) => r.unit.id), [into.id]);
    });
  });
}
