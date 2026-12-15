import 'package:dental_trait_recorder/catalog/teeth.dart';
import 'package:dental_trait_recorder/cloud/records.dart';
import 'package:dental_trait_recorder/data/model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final t0 = DateTime.utc(2026, 12, 12, 10);

  test('a unit survives json', () {
    final r = UnitRecord(
      unit: const Unit(
          id: 'u1',
          kind: UnitKind.individual,
          code: 'UE-104',
          labels: {'site': 'A'},
          scores: {'torus_palatinus': 2, 'rocker_jaw': notObservable},
          absent: [AbsentTooth(Jaw.upper, Side.right, ToothType.m3)]),
      createdBy: 'AE',
      createdAt: t0,
      modifiedAt: t0.add(const Duration(hours: 1)),
      version: 3,
      deleted: false,
    );
    final back = UnitRecord.fromJson(r.toJson());
    expect(back.unit.code, 'UE-104');
    expect(back.unit.kind, UnitKind.individual);
    expect(back.unit.labels, {'site': 'A'});
    expect(back.unit.scores, {'torus_palatinus': 2, 'rocker_jaw': notObservable});
    expect(back.unit.absent, [const AbsentTooth(Jaw.upper, Side.right, ToothType.m3)]);
    expect(back.createdBy, 'AE');
    expect(back.createdAt, t0);
    expect(back.modifiedAt, t0.add(const Duration(hours: 1)));
    expect(back.version, 3);
    expect(back.deleted, isFalse);
  });

  test('a server row with extra columns is read', () {
    final j = {
      'id': 'u1', 'project_id': 'p1', 'kind': 'isolated', 'code': 'D-1', 'labels': {}, 'scores': {}, 'absent': [],
      'created_by': 'AE', 'created_at': '2026-12-12T10:00:00+00:00', 'modified_at': '2026-12-12T10:00:00+00:00',
      'version': 1, 'deleted': true, 'updated_at': '2026-12-12T10:00:01+00:00',
    };
    final r = UnitRecord.fromJson(j);
    expect(r.unit.kind, UnitKind.isolated);
    expect(r.deleted, isTrue);
    expect(r.createdAt, t0);
  });

  test('a tooth survives json', () {
    final r = ToothRecord(
      tooth: const Tooth(
          id: 't1', unitId: 'u1', dentition: Dentition.permanent, jaw: Jaw.lower, side: Side.left,
          type: ToothType.m2, inventoryNo: 'D-0231', labels: {'wear': '3'},
          scores: {'groove_pattern': 1, 'cusp_number': notObservable}, createdBy: 'AE'),
      createdBy: 'AE',
      createdAt: t0,
      modifiedAt: t0,
      version: 2,
      deleted: true,
    );
    final back = ToothRecord.fromJson(r.toJson());
    expect(back.tooth.unitId, 'u1');
    expect(back.tooth.jaw, Jaw.lower);
    expect(back.tooth.side, Side.left);
    expect(back.tooth.type, ToothType.m2);
    expect(back.tooth.inventoryNo, 'D-0231');
    expect(back.tooth.labels, {'wear': '3'});
    expect(back.tooth.scores, {'groove_pattern': 1, 'cusp_number': notObservable});
    expect(back.version, 2);
    expect(back.deleted, isTrue);
  });

  test('a project definition survives json', () {
    final d = ProjectDef(
      id: 'p1',
      name: 'Pottery Hill',
      labels: const [
        LabelDef(id: 'site', name: 'Site', level: LabelLevel.individual),
        LabelDef(
            id: 'sex', name: 'Sex', level: LabelLevel.individual, kind: LabelKind.choice, options: ['F', 'M'],
            required: true),
      ],
      activeTraits: {'carabelli', 'shoveling'},
      version: 4,
    );
    final back = ProjectDef.fromJson(d.toJson());
    expect(back.name, 'Pottery Hill');
    expect(back.labels.map((l) => l.id), ['site', 'sex']);
    expect(back.labels[1].kind, LabelKind.choice);
    expect(back.labels[1].options, ['F', 'M']);
    expect(back.labels[1].required, isTrue);
    expect(back.activeTraits, {'carabelli', 'shoveling'});
    expect(back.version, 4);
  });
}
