import 'package:dental_trait_recorder/catalog/teeth.dart';
import 'package:dental_trait_recorder/cloud/cloud_api.dart';
import 'package:dental_trait_recorder/cloud/records.dart';
import 'package:dental_trait_recorder/cloud/supabase_cloud_api.dart';
import 'package:dental_trait_recorder/data/model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final t0 = DateTime.utc(2026, 12, 12);

  test('a unit row round-trips through the RPC shape', () {
    final u = UnitRecord(
        unit: const Unit(id: 'u1', kind: UnitKind.isolated, code: 'D-1', scores: {'torus_mandibularis': 1}),
        createdBy: 'AE', createdAt: t0, modifiedAt: t0, version: 2, deleted: false);
    final row = {...SupabaseCloudApi.unitToRpc(u), 'project_id': 'p1', 'updated_at': t0.toIso8601String()};
    final back = SupabaseCloudApi.unitFromRow(row);
    expect(back.unit.code, 'D-1');
    expect(back.unit.scores, {'torus_mandibularis': 1});
    expect(back.version, 2);
  });

  test('a tooth row round-trips through the RPC shape', () {
    final t = ToothRecord(
        tooth: const Tooth(id: 't1', unitId: 'u1', dentition: Dentition.permanent, jaw: Jaw.upper, side: Side.left,
            type: ToothType.i1, scores: {'shoveling': notObservable}),
        createdBy: 'AE', createdAt: t0, modifiedAt: t0, version: 1, deleted: false);
    final back = SupabaseCloudApi.toothFromRow(SupabaseCloudApi.toothToRpc(t));
    expect(back.tooth.scores, {'shoveling': notObservable});
    expect(back.tooth.side, Side.left);
  });

  test('a project row round-trips', () {
    const d = ProjectDef(id: 'p1', name: 'P', labels: [], activeTraits: {'carabelli'}, version: 3);
    expect(SupabaseCloudApi.defFromRow(SupabaseCloudApi.defToRpc(d)).activeTraits, {'carabelli'});
  });

  test('pages continue after the last row seen, by time and then id', () {
    expect(SupabaseCloudApi.afterRow('2026-12-12T10:00:00.123456+00:00', 'u9'),
        'updated_at.gt."2026-12-12T10:00:00.123456+00:00",'
        'and(updated_at.eq."2026-12-12T10:00:00.123456+00:00",id.gt.u9)');
  });

  test('every push answer maps to its result', () {
    expect(SupabaseCloudApi.resultFromRpc({'status': 'ok', 'version': 4}),
        isA<PushOk>().having((r) => r.version, 'version', 4));
    expect(SupabaseCloudApi.resultFromRpc({'status': 'conflict', 'row': {'id': 'u1'}}), isA<PushConflict>());
    expect(SupabaseCloudApi.resultFromRpc({'status': 'unit_missing'}), isA<UnitMissing>());
    final taken = SupabaseCloudApi.resultFromRpc({
      'status': 'code_taken',
      'row': {
        'id': 'u9', 'kind': 'individual', 'code': 'UE-104', 'created_at': t0.toIso8601String(),
        'modified_at': t0.toIso8601String(), 'version': 1, 'deleted': false,
      },
    });
    expect(taken, isA<CodeTaken>().having((c) => c.existing.unit.code, 'code', 'UE-104'));
  });
}
