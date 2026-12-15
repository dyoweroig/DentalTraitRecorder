import 'dart:io';

import 'package:dental_trait_recorder/backup/backup_service.dart';
import 'package:dental_trait_recorder/catalog/catalog.dart';
import 'package:dental_trait_recorder/catalog/teeth.dart';
import 'package:dental_trait_recorder/cloud/records.dart';
import 'package:dental_trait_recorder/data/local_store.dart';
import 'package:dental_trait_recorder/data/model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../analysis/fixtures.dart' as fx;

void main() {
  late Directory dir;
  late LocalStore s;
  final t0 = DateTime.utc(2026, 12, 12, 10);

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('dtr_sync');
    s = await LocalStore.create(File('${dir.path}/p.sqlite'), name: 'T', observer: 'AE', labels: const [
      LabelDef(id: 'site', name: 'Site', level: LabelLevel.individual),
      LabelDef(id: 'sex', name: 'Sex', level: LabelLevel.individual),
    ]);
  });
  tearDown(() async {
    await s.close();
    dir.deleteSync(recursive: true);
  });

  Tooth tooth(String unitId, {ToothType type = ToothType.m1}) =>
      Tooth(id: '', unitId: unitId, dentition: Dentition.permanent, jaw: Jaw.upper, side: Side.right, type: type);

  UnitRecord remoteUnit(String id, String code, {Map<String, String> labels = const {}, int version = 1,
          bool deleted = false}) =>
      UnitRecord(
          unit: Unit(id: id, kind: UnitKind.individual, code: code, labels: labels),
          createdBy: 'XY', createdAt: t0, modifiedAt: t0, version: version, deleted: deleted);

  test('a local project marks nothing pending', () async {
    final u = await s.addUnit(UnitKind.individual, 'UE-1');
    await s.addTooth(tooth(u.id));
    expect(s.isTeam, isFalse);
    expect(await s.pendingUnits(), isEmpty);
    expect(await s.pendingTeeth(), isEmpty);
  });

  group('team project', () {
    setUp(() => s.linkToCloud('p1', 'https://x.supabase.co'));

    test('writes are pending until synced, and edits after a sync are based on it', () async {
      expect(s.cloudId, 'p1');
      expect(s.serverUrl, 'https://x.supabase.co');
      final u = await s.addUnit(UnitKind.individual, 'UE-1');
      await s.addTooth(tooth(u.id));
      final units = await s.pendingUnits();
      final teeth = await s.pendingTeeth();
      expect(units.single.unit.id, u.id);
      expect(units.single.version, 1);
      expect(teeth.single.version, 1);
      await s.markSynced('unit', u.id, 1, pushedVersion: 1);
      expect(await s.pendingUnits(), isEmpty);
      await s.saveUnit(u.copyWith(labels: {'site': 'A'}));
      expect((await s.pendingUnits()).single.unit.labels, {'site': 'A'});
      expect(await s.baseVersion('unit', u.id), 1);
    });

    test('a row edited during its push stays pending', () async {
      final u = await s.addUnit(UnitKind.individual, 'UE-1');
      final pushed = (await s.pendingUnits()).single.version;
      await s.saveUnit(u.copyWith(labels: {'site': 'B'}));
      await s.markSynced('unit', u.id, 1, pushedVersion: pushed);
      expect(await s.pendingUnits(), hasLength(1));
      expect(await s.baseVersion('unit', u.id), 1);
    });

    test('a remote unit does not overwrite a pending local edit unless forced', () async {
      final u = await s.addUnit(UnitKind.individual, 'UE-1', labels: {'site': 'mine'});
      expect(await s.applyRemoteUnit(remoteUnit(u.id, 'UE-1', labels: {'site': 'theirs'}, version: 2)), isFalse);
      expect((await s.unitById(u.id))!.labels, {'site': 'mine'});
      expect(await s.applyRemoteUnit(remoteUnit(u.id, 'UE-1', labels: {'site': 'theirs'}, version: 2), force: true),
          isTrue);
      expect((await s.unitById(u.id))!.labels, {'site': 'theirs'});
      expect(await s.pendingUnits(), isEmpty);
      expect(await s.baseVersion('unit', u.id), 2);
    });

    test('a local edit made while a pull applies the same unit is never overwritten', () async {
      final u = await s.addUnit(UnitKind.individual, 'UE-1');
      await s.markSynced('unit', u.id, 1, pushedVersion: 1);
      final pull = s.applyRemoteUnit(remoteUnit(u.id, 'UE-1', labels: {'site': 'theirs'}, version: 2));
      await s.saveUnit(u.copyWith(labels: {'site': 'mine'}));
      await pull;
      final after = await s.unitById(u.id);
      final pending = await s.pendingUnits();
      // Either order is fine, as long as the user's edit survives and still goes up.
      expect(after!.labels, {'site': 'mine'});
      expect(pending.single.unit.labels, {'site': 'mine'});
    });

    test('a remote unit may share a code with a local one until the push', () async {
      await s.addUnit(UnitKind.individual, 'UE-1');
      await s.applyRemoteUnit(remoteUnit('r1', 'UE-1'));
      expect((await s.units()).where((u) => u.code == 'UE-1'), hasLength(2));
    });

    test('a remote tooth is applied and its record read back', () async {
      await s.applyRemoteUnit(remoteUnit('r1', 'UE-1'));
      final t = ToothRecord(
          tooth: const Tooth(id: 'rt', unitId: 'r1', dentition: Dentition.permanent, jaw: Jaw.lower, side: Side.left,
              type: ToothType.m2, scores: {'groove_pattern': 2}, createdBy: 'XY'),
          createdBy: 'XY', createdAt: t0, modifiedAt: t0, version: 1, deleted: false);
      expect(await s.applyRemoteTooth(t), isTrue);
      expect((await s.teethOf('r1')).single.scores, {'groove_pattern': 2});
      expect((await s.toothRecord('rt'))!.createdBy, 'XY');
      expect(await s.pendingTeeth(), isEmpty);
    });

    test('a unit deleted elsewhere while it has pending teeth here becomes a conflict', () async {
      await s.applyRemoteUnit(remoteUnit('r1', 'UE-1'));
      await s.addTooth(tooth('r1', type: ToothType.m2));
      expect(await s.applyRemoteUnit(remoteUnit('r1', 'UE-1', version: 2, deleted: true)), isTrue);
      expect(await s.unitById('r1'), isNotNull);
      final c = (await s.conflicts()).single;
      expect((c.kind, c.rowId, c.reason), ('unit', 'r1', 'deleted'));
      expect(UnitRecord.fromJson(c.server).deleted, isTrue);
      await s.removeConflict('unit', 'r1');
      expect(await s.conflicts(), isEmpty);
    });

    test('a unit deleted elsewhere with nothing pending here is deleted', () async {
      await s.applyRemoteUnit(remoteUnit('r1', 'UE-1'));
      await s.applyRemoteUnit(remoteUnit('r1', 'UE-1', version: 2, deleted: true));
      expect(await s.unitById('r1'), isNull);
      expect(await s.conflicts(), isEmpty);
    });

    test('rows never uploaded can be discarded', () async {
      final u = await s.addUnit(UnitKind.individual, 'UE-1');
      final t = await s.addTooth(tooth(u.id));
      await s.discardTooth(t.id);
      await s.discardUnit(u.id);
      expect(await s.pendingUnits(), isEmpty);
      expect(await s.pendingTeeth(), isEmpty);
      expect(await s.unitRecord(u.id), isNull);
    });

    test('last pull is remembered', () async {
      expect(await s.lastPull(), isNull);
      await s.setLastPull(t0);
      expect(await s.lastPull(), t0);
    });

    test('unlinking leaves a stand-alone project', () async {
      await s.addUnit(UnitKind.individual, 'UE-1');
      await s.addConflict('unit', 'x', 'edited', const {});
      await s.unlinkFromCloud();
      expect(s.cloudId, isNull);
      expect(await s.pendingUnits(), isEmpty);
      expect(await s.conflicts(), isEmpty);
    });
  });

  test('replaceDefinition renames, reorders and drops labels and sets active traits', () async {
    await s.replaceDefinition(ProjectDef(
      id: s.projectId,
      name: 'Renamed',
      labels: const [
        LabelDef(id: 'sex', name: 'Sex', level: LabelLevel.individual),
        LabelDef(id: 'wear', name: 'Wear', level: LabelLevel.tooth),
      ],
      activeTraits: {'carabelli'},
      version: 3,
    ));
    expect(s.projectName, 'Renamed');
    expect((await s.labels()).map((l) => l.id), ['sex', 'wear']);
    expect(s.activeTraits, {'carabelli'});
    expect(s.defVersion, 3);
  });

  test('a Plan 1 project file opens and keeps its data', () async {
    final copy = File('test/fixtures/plan1_project.sqlite').copySync('${dir.path}/old.sqlite');
    final old = await LocalStore.open(copy);
    try {
      final u = (await old.units()).single;
      expect(u.code, 'UE-1');
      expect((await old.teethOf(u.id)).single.scores, {'carabelli': 3});
      expect(old.cloudId, isNull);
    } finally {
      await old.close();
    }
  });

  test('restoring a backup of a team project gives a stand-alone project', () async {
    await s.linkToCloud('p1', 'https://x.supabase.co');
    await s.addUnit(UnitKind.individual, 'UE-1');
    final Catalog catalog = fx.catalog;
    final service = BackupService(Directory('${dir.path}/b'), catalog: catalog);
    final info = (await service.backup(s))!;
    final restored = await LocalStore.open(await service.restore(info, Directory('${dir.path}/r')));
    try {
      expect(restored.cloudId, isNull);
      expect(await restored.pendingUnits(), isEmpty);
      expect(await restored.units(), hasLength(1));
    } finally {
      await restored.close();
    }
  });
}
