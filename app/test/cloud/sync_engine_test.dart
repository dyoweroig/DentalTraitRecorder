import 'dart:io';

import 'package:dental_trait_recorder/catalog/teeth.dart';
import 'package:dental_trait_recorder/cloud/cloud_api.dart';
import 'package:dental_trait_recorder/cloud/records.dart';
import 'package:dental_trait_recorder/cloud/sync_engine.dart';
import 'package:dental_trait_recorder/data/local_store.dart';
import 'package:dental_trait_recorder/data/model.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_cloud_api.dart';

/// Two devices, A and B, on one fake team server.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true; // two devices = two databases, on purpose
  const p = 'p1';
  late Directory dir;
  late FakeServer server;
  late FakeCloudApi apiA, apiB;
  late LocalStore a, b;
  late SyncEngine ea, eb;

  Future<LocalStore> device(String name) async {
    final s = await LocalStore.create(File('${dir.path}/$name.sqlite'), name: 'Pottery Hill', observer: name,
        labels: const [LabelDef(id: 'site', name: 'Site', level: LabelLevel.individual)]);
    await s.linkToCloud(p, 'https://x.supabase.co');
    return s;
  }

  SyncEngine engine(LocalStore s, CloudApi api, {bool allowOffline = true}) =>
      SyncEngine(s, api, period: const Duration(hours: 1), allowOffline: allowOffline);

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('dtr_engine');
    server = FakeServer();
    apiA = FakeCloudApi(server, 'a@uni.edu');
    apiB = FakeCloudApi(server, 'b@uni.edu');
    await apiA.createProject(const ProjectDef(id: p, name: 'Pottery Hill', labels: [
      LabelDef(id: 'site', name: 'Site', level: LabelLevel.individual),
    ], activeTraits: {}, version: 0));
    await apiA.setMember(p, 'b@uni.edu', 'editor');
    a = await device('A');
    b = await device('B');
    ea = engine(a, apiA);
    eb = engine(b, apiB);
  });

  tearDown(() async {
    await ea.dispose();
    await eb.dispose();
    await a.close();
    await b.close();
    dir.deleteSync(recursive: true);
  });

  Tooth tooth(String unitId, {Jaw jaw = Jaw.upper, Side side = Side.right, ToothType type = ToothType.m1,
          Map<String, Object> scores = const {}}) =>
      Tooth(id: '', unitId: unitId, dentition: Dentition.permanent, jaw: jaw, side: side, type: type, scores: scores);

  Future<Set<String>> teethLabels(LocalStore s, String code) async {
    final u = (await s.units()).where((u) => u.code == code).toList();
    expect(u, hasLength(1), reason: 'one $code');
    return {for (final t in await s.teethOf(u.single.id)) '${t.label} ${t.side.name}'};
  }

  test('a unit and its tooth reach the other device', () async {
    final u = await a.addUnit(UnitKind.individual, 'UE-1');
    await a.addTooth(tooth(u.id));
    await ea.syncNow();
    await eb.syncNow();
    expect(await teethLabels(b, 'UE-1'), {'UM1 right'});
    expect(ea.status.value.pending, 0);
  });

  test('pending changes survive a restart and push on the next sync', () async {
    apiA.offline = true;
    final u = await a.addUnit(UnitKind.individual, 'UE-1');
    await ea.syncNow();
    expect(ea.status.value.connection, Connection.offline);
    expect(ea.status.value.pending, 1);
    await ea.dispose();
    await a.close();
    a = await LocalStore.open(File('${dir.path}/A.sqlite'));
    apiA.offline = false;
    ea = engine(a, apiA);
    await ea.syncNow();
    expect(server.liveUnits(p).single.unit.id, u.id);
  });

  test('the same new ID on two offline devices: the second merges and nothing is lost', () async {
    final ua = await a.addUnit(UnitKind.individual, 'UE-104', labels: {'site': 'A'});
    await a.addTooth(tooth(ua.id));
    final ub = await b.addUnit(UnitKind.individual, 'UE-104');
    await b.addTooth(tooth(ub.id, jaw: Jaw.lower, side: Side.left));
    await ea.syncNow();
    await eb.syncNow();

    final c = (await b.conflicts()).single;
    expect((c.kind, c.reason), ('unit', 'code_taken'));
    expect(await b.teethOf(ub.id), hasLength(1));
    expect(server.liveTeeth(p), hasLength(1));

    await eb.resolveCodeTaken(c);
    await eb.syncNow();
    await ea.syncNow();
    expect(await b.conflicts(), isEmpty);
    expect(await teethLabels(b, 'UE-104'), {'UM1 right', 'LM1 left'});
    expect(await teethLabels(a, 'UE-104'), {'UM1 right', 'LM1 left'});
    expect(server.liveUnits(p).where((u) => u.unit.code == 'UE-104'), hasLength(1));
    expect(server.liveTeeth(p), hasLength(2));
    expect(eb.status.value.pending, 0);
  });

  test('the same new ID: renaming keeps both individuals', () async {
    await a.addUnit(UnitKind.individual, 'UE-104');
    final ub = await b.addUnit(UnitKind.individual, 'UE-104');
    await b.addTooth(tooth(ub.id));
    await ea.syncNow();
    await eb.syncNow();
    await eb.resolveCodeTaken((await b.conflicts()).single, renameTo: 'UE-105');
    await eb.syncNow();
    await ea.syncNow();
    expect((await a.units()).map((u) => u.code).toSet(), {'UE-104', 'UE-105'});
    expect((await b.units()).map((u) => u.code).toSet(), {'UE-104', 'UE-105'});
    expect(await teethLabels(a, 'UE-105'), {'UM1 right'});
  });

  test('a taken ID held by an isolated tooth cannot be merged into, only renamed', () async {
    await a.addUnit(UnitKind.isolated, 'D-1');
    await b.addUnit(UnitKind.individual, 'D-1');
    await ea.syncNow();
    await eb.syncNow();
    final c = (await b.conflicts()).single;
    expect(() => eb.resolveCodeTaken(c), throwsArgumentError);
    await eb.resolveCodeTaken(c, renameTo: 'UE-9');
    await eb.syncNow();
    expect(server.liveUnits(p).map((u) => u.unit.code).toSet(), {'D-1', 'UE-9'});
  });

  group('the same tooth edited on two devices', () {
    late String toothId;
    setUp(() async {
      final u = await a.addUnit(UnitKind.individual, 'UE-1');
      toothId = (await a.addTooth(tooth(u.id, scores: {'carabelli': 1}))).id;
      await ea.syncNow();
      await eb.syncNow();
      apiB.offline = true;
      final ta = (await a.toothRecord(toothId))!.tooth;
      await a.saveTooth(ta.copyWith(scores: {'carabelli': 3}));
      await ea.syncNow();
      final tb = (await b.toothRecord(toothId))!.tooth;
      await b.saveTooth(tb.copyWith(scores: {'carabelli': 5}));
      apiB.offline = false;
      await eb.syncNow();
    });

    test('becomes a conflict and nothing is overwritten before the choice', () async {
      final c = (await b.conflicts()).single;
      expect((c.kind, c.rowId, c.reason), ('tooth', toothId, 'edited'));
      expect((await b.toothRecord(toothId))!.tooth.scores, {'carabelli': 5});
      expect(server.teeth[p]![toothId]!.$1.tooth.scores, {'carabelli': 3});
    });

    test('keep mine puts it on the server and on the other device', () async {
      await eb.resolve((await b.conflicts()).single, keepMine: true);
      await eb.syncNow();
      await ea.syncNow();
      expect((await a.toothRecord(toothId))!.tooth.scores, {'carabelli': 5});
      expect(await b.conflicts(), isEmpty);
    });

    test('keep theirs takes the server version', () async {
      await eb.resolve((await b.conflicts()).single, keepMine: false);
      expect((await b.toothRecord(toothId))!.tooth.scores, {'carabelli': 3});
      expect(eb.status.value.pending, 0);
      expect(eb.status.value.conflicts, 0);
    });
  });

  group('an individual deleted elsewhere while this device added a tooth', () {
    late String unitId;
    setUp(() async {
      unitId = (await a.addUnit(UnitKind.individual, 'UE-1')).id;
      await ea.syncNow();
      await eb.syncNow();
      apiB.offline = true;
      await b.addTooth(tooth(unitId, type: ToothType.m2, jaw: Jaw.lower, side: Side.left));
      await a.deleteUnit(unitId);
      await ea.syncNow();
      apiB.offline = false;
      await eb.syncNow();
    });

    test('asks, and the tooth stays visible', () async {
      final c = (await b.conflicts()).single;
      expect((c.kind, c.rowId, c.reason), ('unit', unitId, 'deleted'));
      expect(await b.teethOf(unitId), hasLength(1));
    });

    test('keep it restores the individual with the tooth on both devices', () async {
      await eb.resolve((await b.conflicts()).single, keepMine: true);
      await eb.syncNow();
      await ea.syncNow();
      expect(await teethLabels(a, 'UE-1'), {'LM2 left'});
      expect(await teethLabels(b, 'UE-1'), {'LM2 left'});
    });

    test('delete it removes the individual and the tooth everywhere', () async {
      await eb.resolve((await b.conflicts()).single, keepMine: false);
      await eb.syncNow();
      expect(await b.unitById(unitId), isNull);
      expect(await b.allTeeth(), isEmpty);
      expect(server.liveTeeth(p), isEmpty);
      expect(eb.status.value.pending, 0);
    });
  });

  group('an individual deleted offline while the other device added a tooth to it', () {
    late String unitId;
    setUp(() async {
      final u = await a.addUnit(UnitKind.individual, 'UE-5');
      unitId = u.id;
      await a.addTooth(tooth(u.id));
      await ea.syncNow();
      await eb.syncNow();
      apiA.offline = true;
      await a.deleteUnit(unitId);
      await b.addTooth(tooth(unitId, type: ToothType.m2, jaw: Jaw.lower, side: Side.left));
      await eb.syncNow();
      apiA.offline = false;
      await ea.syncNow();
    });

    test('the deleting device is asked, and the new tooth stays live meanwhile', () async {
      final c = (await a.conflicts()).single;
      expect((c.kind, c.rowId, c.reason), ('unit', unitId, 'has_teeth'));
      expect(server.liveUnits(p).map((u) => u.unit.id), [unitId]);
      expect(server.liveTeeth(p).map((t) => t.tooth.type), [ToothType.m2]);
    });

    test('keep it: the individual stays with the new tooth on both devices', () async {
      await ea.resolve((await a.conflicts()).single, keepMine: false);
      await ea.syncNow();
      await eb.syncNow();
      expect(await teethLabels(a, 'UE-5'), {'LM2 left'});
      expect(await teethLabels(b, 'UE-5'), {'LM2 left'});
    });

    test('delete it: the individual and every tooth go, on both devices', () async {
      await ea.resolve((await a.conflicts()).single, keepMine: true);
      await ea.syncNow();
      await eb.syncNow();
      expect(server.liveUnits(p), isEmpty);
      expect(server.liveTeeth(p), isEmpty);
      expect(await b.units(), isEmpty);
      expect(await a.conflicts(), isEmpty);
    });
  });

  test('going offline and back online is reported once each', () async {
    final events = <SyncEvent>[];
    ea.events.listen(events.add);
    apiA.offline = true;
    await a.addUnit(UnitKind.individual, 'UE-1');
    await ea.syncNow();
    await ea.syncNow();
    apiA.offline = false;
    await ea.syncNow();
    await Future<void>.delayed(Duration.zero);
    expect(events.whereType<WentOffline>(), hasLength(1));
    expect(events.whereType<BackOnline>().single.synced, 1);
  });

  group('phone', () {
    late SyncEngine phone;
    setUp(() => phone = engine(b, apiB, allowOffline: false));
    tearDown(() => phone.dispose());

    test('a save while offline is refused and nothing changes', () async {
      apiB.offline = true;
      await expectLater(phone.write(() => b.addUnit(UnitKind.individual, 'UE-1')),
          throwsA(isA<NeedsConnection>().having((e) => e.keptOnDevice, 'kept', isFalse)));
      expect(await b.units(), isEmpty);
    });

    test('a save online returns once it is on the server', () async {
      final u = await phone.write(() => b.addUnit(UnitKind.individual, 'UE-1'));
      expect(server.liveUnits(p).single.unit.id, u.id);
      expect(await b.pendingUnits(), isEmpty);
    });

    test('saves run in the order they were made, even when the network answers out of order', () async {
      final u = await phone.write(() => b.addUnit(UnitKind.individual, 'UE-1'));
      apiB.nextFetchDelay = const Duration(milliseconds: 80);
      final first = phone.write(() => b.saveUnit(u.copyWith(labels: {'site': 'Nor'})));
      final second = phone.write(() => b.saveUnit(u.copyWith(labels: {'site': 'North'})));
      await Future.wait([first, second]);
      expect((await b.unitById(u.id))!.labels, {'site': 'North'});
      expect(server.units[p]![u.id]!.$1.unit.labels, {'site': 'North'});
    });

    test('a save the server refuses is not reported as done', () async {
      const refusal = 'You do not have permission for this project';
      apiB.refusePushes = refusal;
      await expectLater(
          phone.write(() => b.addUnit(UnitKind.individual, 'UE-1')),
          throwsA(isA<NotUploaded>()
              .having((e) => e.reason, 'reason', refusal)
              .having((e) => (e.result as Unit).code, 'result', 'UE-1')));
      expect(await b.units(), hasLength(1));
      apiB.refusePushes = null;
      await phone.syncNow();
      expect(server.liveUnits(p), hasLength(1));
    });

    test('a save that ends in a conflict points to it; later saves are judged on their own', () async {
      await a.addUnit(UnitKind.individual, 'UE-1');
      await ea.syncNow();
      await expectLater(phone.write(() => b.addUnit(UnitKind.individual, 'UE-1')),
          throwsA(isA<NotUploaded>().having((e) => e.reason, 'reason', 'see the conflicts at the top')));
      final u = await phone.write(() => b.addUnit(UnitKind.individual, 'UE-2'));
      expect(u.code, 'UE-2');
    });

    test('a save that reached the phone but not the server says so', () async {
      await expectLater(
          phone.write(() async {
            final u = await b.addUnit(UnitKind.individual, 'UE-1');
            apiB.offline = true;
            return u;
          }),
          throwsA(isA<NeedsConnection>()
              .having((e) => e.keptOnDevice, 'kept', isTrue)
              .having((e) => (e.result as Unit).code, 'result', 'UE-1')));
      expect(await b.pendingUnits(), hasLength(1));
    });
  });

  group('settings', () {
    test('need a connection', () async {
      apiA.offline = true;
      await expectLater(ea.changeDefinition(() => a.rename('Offline name')), throwsA(isA<NeedsConnection>()));
      expect(a.projectName, 'Pottery Hill');
    });

    test('reach the other device', () async {
      final changed = <SyncEvent>[];
      eb.events.listen(changed.add);
      await ea.syncNow();
      await eb.syncNow();
      await ea.changeDefinition(
          () => a.saveLabel(const LabelDef(id: 'period', name: 'Period', level: LabelLevel.individual)));
      await eb.syncNow();
      await Future<void>.delayed(Duration.zero);
      expect((await b.labels()).map((l) => l.id), ['site', 'period']);
      expect(changed.whereType<DefinitionChanged>(), isNotEmpty);
    });

    group('deleting a label', () {
      late String unitId;
      setUp(() async {
        await apiA.setMember(p, 'b@uni.edu', 'owner');
        unitId = (await a.addUnit(UnitKind.individual, 'UE-1', labels: {'site': 'North'})).id;
        await ea.syncNow();
        await eb.syncNow();
      });

      Future<void> deleteSite() => ea.changeDefinition(() => a.removeLabelDef('site'),
          afterAccepted: () => a.clearLabelValues('site'));

      test('accepted: the values go on every device', () async {
        await deleteSite();
        await ea.syncNow();
        await eb.syncNow();
        expect(server.units[p]![unitId]!.$1.unit.labels, isEmpty);
        expect((await b.labels()).map((l) => l.id), isNot(contains('site')));
      });

      test('refused because the settings changed elsewhere: no value is lost anywhere', () async {
        await eb.changeDefinition(() => b.rename('From B'));
        await expectLater(deleteSite(), throwsA(isA<CloudDenied>()));
        await ea.syncNow();
        await eb.syncNow();
        expect(server.units[p]![unitId]!.$1.unit.labels, {'site': 'North'});
        expect((await a.unitById(unitId))!.labels, {'site': 'North'});
        expect((await a.labels()).map((l) => l.id), contains('site'));
      });

      test('cut off before the server answered: no value is lost anywhere', () async {
        apiA.offlineAfter = apiA.calls + 1;
        await expectLater(deleteSite(), throwsA(isA<NeedsConnection>()));
        apiA.offlineAfter = null;
        apiA.offline = false;
        await ea.syncNow();
        expect(server.units[p]![unitId]!.$1.unit.labels, {'site': 'North'});
        expect((await a.unitById(unitId))!.labels, {'site': 'North'});
        expect((await a.labels()).map((l) => l.id), contains('site'));
      });
    });

    test('changed on another device meanwhile: the server version wins and the user is told', () async {
      await apiA.setMember(p, 'b@uni.edu', 'owner');
      await ea.syncNow();
      await eb.syncNow();
      await ea.changeDefinition(() => a.rename('From A'));
      await expectLater(
          eb.changeDefinition(() => b.rename('From B')),
          throwsA(isA<CloudDenied>().having((e) => e.message, 'message',
              'Settings were changed on another device. Your change was not saved.')));
      expect(b.projectName, 'From A');
    });
  });

  test('a tooth whose unit has a taken code waits, then goes up after the merge', () async {
    await a.addUnit(UnitKind.individual, 'UE-7');
    await ea.syncNow();
    final ub = await b.addUnit(UnitKind.individual, 'UE-7');
    await b.addTooth(tooth(ub.id));
    await eb.syncNow();
    expect(server.liveTeeth(p), isEmpty);
    expect(eb.status.value.pending, 2);
    await eb.resolveCodeTaken((await b.conflicts()).single);
    await eb.syncNow();
    expect(server.liveTeeth(p), hasLength(1));
  });

  test('a merge uses the server unit as it is now, not as it was when the conflict was found', () async {
    final ua = await a.addUnit(UnitKind.individual, 'UE-3');
    await ea.syncNow();
    await b.addUnit(UnitKind.individual, 'UE-3');
    await eb.syncNow();
    final c = (await b.conflicts()).single;
    await a.saveUnit(ua.copyWith(labels: {'site': 'Later'}));
    await ea.syncNow();
    await eb.syncNow();
    await eb.resolveCodeTaken(c);
    await eb.syncNow();
    expect(await b.conflicts(), isEmpty);
    expect(server.units[p]![ua.id]!.$1.unit.labels, {'site': 'Later'});
    expect((await b.unitById(ua.id))!.labels, {'site': 'Later'});
  });

  test('a rename into a merge keeps label clashes resolved', () async {
    await a.addUnit(UnitKind.individual, 'UE-8', labels: {'site': 'North'});
    await ea.syncNow();
    final ub = await b.addUnit(UnitKind.individual, 'UE-8', labels: {'site': 'South'});
    await eb.syncNow();
    final c = (await b.conflicts()).single;
    expect((await eb.codeTakenClashes(c)).single.labelId, 'site');
    await eb.resolveCodeTaken(c, resolved: {'site': 'South'});
    await eb.syncNow();
    await ea.syncNow();
    expect((await a.units()).single.labels['site'], 'South');
    expect(await b.unitRecord(ub.id), isNull);
  });
}
