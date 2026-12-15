import 'dart:io';

import 'package:dental_trait_recorder/backup/backup_service.dart';
import 'package:dental_trait_recorder/catalog/teeth.dart';
import 'package:dental_trait_recorder/cloud/cloud_api.dart';
import 'package:dental_trait_recorder/cloud/sync_engine.dart';
import 'package:dental_trait_recorder/cloud/team_projects.dart';
import 'package:dental_trait_recorder/data/local_store.dart';
import 'package:dental_trait_recorder/data/model.dart';
import 'package:dental_trait_recorder/data/unit_ops.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

import '../analysis/fixtures.dart' as fx;
import '../support/fake_cloud_api.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  const url = 'https://x.supabase.co';
  const labels = [LabelDef(id: 'site', name: 'Site', level: LabelLevel.individual)];
  late Directory dir;
  late FakeServer server;
  late FakeCloudApi api;
  final open = <LocalStore>[];

  setUp(() {
    dir = Directory.systemTemp.createTempSync('dtr_team');
    server = FakeServer();
    api = FakeCloudApi(server, 'owner@uni.edu');
  });
  tearDown(() async {
    for (final s in open) {
      await s.close();
    }
    open.clear();
    dir.deleteSync(recursive: true);
  });

  Future<LocalStore> keep(Future<LocalStore> s) async => (await s)..let(open.add);

  test('a new team project is on the server with its owner and members, and linked here', () async {
    final s = await keep(createTeamProject(
        api: api, file: File('${dir.path}/p.sqlite'), name: 'Pottery Hill', observer: 'AE', labels: labels,
        serverUrl: url, members: const [(email: 'Ana@Uni.edu', role: 'editor')]));
    expect(s.cloudId, s.projectId);
    expect(s.serverUrl, url);
    expect(server.defs[s.projectId]!.name, 'Pottery Hill');
    expect(server.members[s.projectId], {'owner@uni.edu': 'owner', 'ana@uni.edu': 'editor'});
    expect(s.defVersion, 1);
  });

  test('opening a team project makes a linked copy with its units', () async {
    final first = await keep(createTeamProject(
        api: api, file: File('${dir.path}/p.sqlite'), name: 'Pottery Hill', observer: 'AE', labels: labels,
        serverUrl: url));
    final u = await first.addUnit(UnitKind.individual, 'UE-1', labels: {'site': 'A'});
    await api.pushUnit(first.projectId, (await first.pendingUnits()).single, baseVersion: 0);

    final copy = await keep(openTeamCopy(
        api: api, projectId: first.projectId, folder: Directory('${dir.path}/Team'), observer: 'XY',
        serverUrl: url));
    expect(copy.cloudId, first.projectId);
    expect(copy.projectName, 'Pottery Hill');
    expect((await copy.units()).single.id, u.id);
    expect((await copy.labels()).single.id, 'site');
    expect(copy.file.parent.path, endsWith('Team'));
  });

  test('opening while offline fails before any file is made', () async {
    api.offline = true;
    await expectLater(
        openTeamCopy(api: api, projectId: 'p', folder: Directory('${dir.path}/Team'), observer: 'XY', serverUrl: url),
        throwsA(isA<CloudOffline>()));
    expect(Directory('${dir.path}/Team').existsSync(), isFalse);
  });

  test('a restored backup of a team copy uploads as a project of its own, with every unit', () async {
    final first = await keep(createTeamProject(
        api: api, file: File('${dir.path}/p.sqlite'), name: 'Pottery Hill', observer: 'AE', labels: labels,
        serverUrl: url));
    final u = await first.addUnit(UnitKind.individual, 'UE-1');
    await first.addTooth(Tooth(id: '', unitId: u.id, dentition: Dentition.permanent, jaw: Jaw.upper,
        side: Side.right, type: ToothType.m1));
    await api.pushUnit(first.projectId, (await first.pendingUnits()).single, baseVersion: 0);
    await api.pushTooth(first.projectId, (await first.pendingTeeth()).single, baseVersion: 0);

    final service = BackupService(Directory('${dir.path}/b'), catalog: fx.catalog);
    final info = (await service.backup(first))!;
    final restored = await keep(LocalStore.open(await service.restore(info, Directory('${dir.path}/r'))));
    await moveToTeam(restored, api, url);
    expect(server.liveUnits(restored.projectId), hasLength(1));
    expect(server.liveTeeth(restored.projectId), hasLength(1));
    expect(server.liveUnits(first.projectId), hasLength(1));
    final t = (await restored.allTeeth()).single;
    expect(t.unitId, (await restored.units()).single.id);
  });

  test('work done during the upload is not lost', () async {
    final s = await keep(LocalStore.create(File('${dir.path}/local.sqlite'), name: 'Local', observer: 'AE',
        labels: labels));
    final u = await s.addUnit(UnitKind.individual, 'UE-0');
    await s.addUnit(UnitKind.individual, 'UE-1');
    api.onCreate = (earlier) async {
      if (earlier != 2) return; // after both units went up
      await s.saveUnit(u.copyWith(labels: {'site': 'During'}));
      await s.addUnit(UnitKind.individual, 'UE-2');
      await s.saveLabel(const LabelDef(id: 'period', name: 'Period', level: LabelLevel.individual));
    };
    await s.addTooth(Tooth(id: '', unitId: u.id, dentition: Dentition.permanent, jaw: Jaw.upper, side: Side.right,
        type: ToothType.m1));
    await moveToTeam(s, api, url, chunk: 2);
    expect((await s.pendingUnits()).map((r) => r.unit.code).toSet(), {'UE-0', 'UE-2'});
    final e = SyncEngine(s, api);
    await e.syncNow();
    await e.dispose();
    expect(server.liveUnits(s.projectId).firstWhere((r) => r.unit.id == u.id).unit.labels, {'site': 'During'});
    expect(server.liveUnits(s.projectId), hasLength(3));
    expect(await s.conflicts(), isEmpty);
    expect(server.defs[s.projectId]!.labels.map((l) => l.id), contains('period'));
  });

  test('an interrupted upload completes on the second try, with no duplicates', () async {
    final s = await keep(LocalStore.create(File('${dir.path}/local.sqlite'), name: 'Local', observer: 'AE',
        labels: labels));
    for (var i = 0; i < 3; i++) {
      final u = await s.addUnit(UnitKind.individual, 'UE-$i');
      await s.addTooth(Tooth(id: '', unitId: u.id, dentition: Dentition.permanent, jaw: Jaw.upper, side: Side.right,
          type: ToothType.m1));
    }
    final gone = await s.addUnit(UnitKind.individual, 'UE-old');
    await s.deleteUnit(gone.id);

    api.failCreateAfter = 1;
    await expectLater(moveToTeam(s, api, url, chunk: 2), throwsA(isA<CloudOffline>()));
    expect(s.cloudId, isNull);

    api.failCreateAfter = null;
    await moveToTeam(s, api, url, chunk: 2);
    expect(s.cloudId, s.projectId);
    expect(server.liveUnits(s.projectId), hasLength(3));
    expect(server.units[s.projectId], hasLength(4));
    expect(server.liveTeeth(s.projectId), hasLength(3));
    expect(await s.pendingUnits(), isEmpty);
    expect(await s.pendingTeeth(), isEmpty);
    expect(await s.baseVersion('unit', (await s.units()).first.id), 1);
  });

  test('changes made between an interrupted upload and the next try reach the server', () async {
    final s = await keep(LocalStore.create(File('${dir.path}/local.sqlite'), name: 'Local', observer: 'AE',
        labels: labels));
    final u = await s.addUnit(UnitKind.individual, 'UE-0');
    Tooth draft(String unit, ToothType type) => Tooth(id: '', unitId: unit, dentition: Dentition.permanent,
        jaw: Jaw.upper, side: Side.right, type: type, scores: const {'carabelli': 1});
    final corrected = await s.addTooth(draft(u.id, ToothType.m1));
    final removed = await s.addTooth(draft(u.id, ToothType.m2));
    for (var i = 1; i < 4; i++) {
      await s.addUnit(UnitKind.individual, 'UE-$i');
    }
    // Everything goes up, but the last answer never arrives.
    api.onCreate = (earlier) async {
      if (earlier == 3) api.failCreateAfter = 4;
    };
    await s.addTooth(draft(u.id, ToothType.m3));
    await expectLater(moveToTeam(s, api, url, chunk: 2), throwsA(isA<CloudOffline>()));
    expect(server.teeth[s.projectId], hasLength(2));

    await s.saveTooth(corrected.copyWith(scores: const {'carabelli': 5}));
    await s.deleteTooth(removed.id);
    await s.saveLabel(const LabelDef(id: 'period', name: 'Period', level: LabelLevel.individual));
    // The ID UE-0 now belongs to another individual.
    await s.renameUnit(u.id, 'UE-9');
    final reused = await s.addUnit(UnitKind.individual, 'UE-0');
    await s.addTooth(draft(reused.id, ToothType.i1));

    api
      ..onCreate = null
      ..failCreateAfter = null;
    await moveToTeam(s, api, url, chunk: 2);
    final e = SyncEngine(s, api);
    await e.syncNow();
    await e.dispose();

    expect((await s.allTeeth()).firstWhere((t) => t.id == corrected.id).scores, {'carabelli': 5});
    expect(server.teeth[s.projectId]![corrected.id]!.$1.tooth.scores, {'carabelli': 5});
    expect((await s.allTeeth()).map((t) => t.id), isNot(contains(removed.id)));
    expect(server.teeth[s.projectId]![removed.id]!.$1.deleted, isTrue);
    expect((await s.labels()).map((l) => l.id), contains('period'));
    expect(server.defs[s.projectId]!.labels.map((l) => l.id), contains('period'));
    expect(server.liveUnits(s.projectId).map((r) => r.unit.code).toSet(), {'UE-0', 'UE-1', 'UE-2', 'UE-3', 'UE-9'});
    expect(server.liveTeeth(s.projectId), hasLength(3));
    expect(await s.conflicts(), isEmpty);
    expect(await s.pendingUnits(), isEmpty);
    expect(await s.pendingTeeth(), isEmpty);
  });
}

extension<T> on T {
  void let(void Function(T) f) => f(this);
}
