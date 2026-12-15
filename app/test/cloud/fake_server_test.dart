import 'package:dental_trait_recorder/catalog/teeth.dart';
import 'package:dental_trait_recorder/cloud/cloud_api.dart';
import 'package:dental_trait_recorder/cloud/records.dart';
import 'package:dental_trait_recorder/data/model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_cloud_api.dart';

/// The fake is the contract the SQL must match: each rule here has a line in role_checks.sql.
void main() {
  final t0 = DateTime.utc(2026, 12, 12);
  late FakeServer server;
  late FakeCloudApi owner;
  const p = 'p1';

  UnitRecord unit(String id, String code, {Map<String, String> labels = const {}, bool deleted = false}) =>
      UnitRecord(
          unit: Unit(id: id, kind: UnitKind.individual, code: code, labels: labels),
          createdBy: 'AE', createdAt: t0, modifiedAt: t0, version: 1, deleted: deleted);

  ToothRecord tooth(String id, String unitId) => ToothRecord(
      tooth: Tooth(id: id, unitId: unitId, dentition: Dentition.permanent, jaw: Jaw.upper, side: Side.right,
          type: ToothType.m1),
      createdBy: 'AE', createdAt: t0, modifiedAt: t0, version: 1, deleted: false);

  setUp(() async {
    server = FakeServer();
    owner = FakeCloudApi(server, 'Owner@Uni.edu');
    await owner.createProject(const ProjectDef(id: p, name: 'Pottery Hill', labels: [], activeTraits: {}, version: 0));
  });

  test('the creator is the owner and the project is listed', () async {
    expect(await owner.myRole(p), 'owner');
    expect((await owner.listProjects()).single.name, 'Pottery Hill');
  });

  test('a code already used by a live unit is taken, written any way', () async {
    expect(await owner.pushUnit(p, unit('u1', 'UE-104'), baseVersion: 0), isA<PushOk>());
    final r = await owner.pushUnit(p, unit('u2', ' ue-104 '), baseVersion: 0);
    expect(r, isA<CodeTaken>().having((c) => c.existing.unit.id, 'existing', 'u1'));
  });

  test('a code frees up when its unit is deleted', () async {
    await owner.pushUnit(p, unit('u1', 'UE-104'), baseVersion: 0);
    await owner.pushUnit(p, unit('u1', 'UE-104', deleted: true), baseVersion: 1);
    expect(await owner.pushUnit(p, unit('u2', 'UE-104'), baseVersion: 0), isA<PushOk>());
  });

  test('a tooth before its unit is unit_missing', () async {
    expect(await owner.pushTooth(p, tooth('t1', 'u1'), baseVersion: 0), isA<UnitMissing>());
    await owner.pushUnit(p, unit('u1', 'UE-1'), baseVersion: 0);
    expect(await owner.pushTooth(p, tooth('t1', 'u1'), baseVersion: 0), isA<PushOk>());
  });

  test('a live tooth for a deleted unit is unit_missing; a deletion still goes up', () async {
    await owner.pushUnit(p, unit('u1', 'UE-1'), baseVersion: 0);
    await owner.pushTooth(p, tooth('t1', 'u1'), baseVersion: 0);
    final gone = ToothRecord(tooth: tooth('t1', 'u1').tooth, createdBy: 'AE', createdAt: t0, modifiedAt: t0,
        version: 1, deleted: true);
    expect(await owner.pushTooth(p, gone, baseVersion: 1), isA<PushOk>());
    await owner.pushUnit(p, unit('u1', 'UE-1', deleted: true), baseVersion: 1);
    expect(await owner.pushTooth(p, tooth('t2', 'u1'), baseVersion: 0), isA<UnitMissing>());
    final gone2 = ToothRecord(tooth: tooth('t2', 'u1').tooth, createdBy: 'AE', createdAt: t0, modifiedAt: t0,
        version: 1, deleted: true);
    expect(await owner.pushTooth(p, gone2, baseVersion: 0), isA<PushOk>());
  });

  test('deleting a unit that still has live teeth on the server answers has_teeth', () async {
    await owner.pushUnit(p, unit('u1', 'UE-1'), baseVersion: 0);
    await owner.pushTooth(p, tooth('t1', 'u1'), baseVersion: 0);
    expect(await owner.pushUnit(p, unit('u1', 'UE-1', deleted: true), baseVersion: 1), isA<HasTeeth>());
    final gone = ToothRecord(tooth: tooth('t1', 'u1').tooth, createdBy: 'AE', createdAt: t0, modifiedAt: t0,
        version: 1, deleted: true);
    await owner.pushTooth(p, gone, baseVersion: 1);
    expect(await owner.pushUnit(p, unit('u1', 'UE-1', deleted: true), baseVersion: 1), isA<PushOk>());
  });

  test('an upload with a unit id from another project is refused', () async {
    await owner.pushUnit(p, unit('u1', 'UE-1'), baseVersion: 0);
    const other = ProjectDef(id: 'p9', name: 'Copy', labels: [], activeTraits: {}, version: 0);
    expect(() => owner.createProject(other, units: [unit('u1', 'UE-1')]), throwsA(isA<CloudDenied>()));
  });

  test('a stale edit is a conflict, but a repeat of the same content is accepted', () async {
    await owner.pushUnit(p, unit('u1', 'UE-1'), baseVersion: 0);
    expect(await owner.pushUnit(p, unit('u1', 'UE-1', labels: {'site': 'A'}), baseVersion: 1),
        isA<PushOk>().having((r) => r.version, 'version', 2));
    expect(await owner.pushUnit(p, unit('u1', 'UE-1', labels: {'site': 'A'}), baseVersion: 1), isA<PushOk>());
    expect(await owner.pushUnit(p, unit('u1', 'UE-1', labels: {'site': 'B'}), baseVersion: 1), isA<PushConflict>());
  });

  test('a lost answer to a create is accepted on retry', () async {
    await owner.pushUnit(p, unit('u1', 'UE-1'), baseVersion: 0);
    expect(await owner.pushUnit(p, unit('u1', 'UE-1'), baseVersion: 0), isA<PushOk>());
  });

  test('a viewer cannot push and a non-member cannot read', () async {
    await owner.setMember(p, 'viewer@uni.edu', 'viewer');
    final viewer = FakeCloudApi(server, 'viewer@uni.edu');
    expect(await viewer.changesSince(p, null), isNotNull);
    expect(() => viewer.pushUnit(p, unit('u1', 'UE-1'), baseVersion: 0), throwsA(isA<CloudDenied>()));
    final outsider = FakeCloudApi(server, 'nobody@uni.edu');
    expect((await outsider.changesSince(p, null)).units, isEmpty);
    expect(() => outsider.fetchDefinition(p), throwsA(isA<CloudDenied>()));
  });

  test('creating twice with the same rows keeps one copy', () async {
    const def = ProjectDef(id: 'p2', name: 'Upload', labels: [], activeTraits: {}, version: 0);
    await owner.createProject(def, units: [unit('u1', 'UE-1')], teeth: [tooth('t1', 'u1')]);
    await owner.createProject(def, units: [unit('u1', 'UE-1')], teeth: [tooth('t1', 'u1')]);
    expect(server.liveUnits('p2'), hasLength(1));
    expect(server.liveTeeth('p2'), hasLength(1));
  });

  test('settings pushed on a stale version are a conflict', () async {
    const def = ProjectDef(id: p, name: 'Renamed', labels: [], activeTraits: {}, version: 1);
    expect(await owner.updateDefinition(def, baseVersion: 1), isA<PushOk>());
    expect(await owner.updateDefinition(def, baseVersion: 1), isA<PushConflict>());
  });

  test('the last owner cannot be removed', () async {
    expect(() => owner.removeMember(p, 'owner@uni.edu'), throwsA(isA<CloudDenied>()));
  });

  test('offline calls throw CloudOffline', () async {
    owner.offline = true;
    expect(() => owner.fetchDefinition(p), throwsA(isA<CloudOffline>()));
  });
}
