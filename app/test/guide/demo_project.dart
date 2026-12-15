import 'dart:io';
import 'dart:math';

import 'package:dental_trait_recorder/catalog/catalog.dart';
import 'package:dental_trait_recorder/catalog/teeth.dart';
import 'package:dental_trait_recorder/data/default_labels.dart';
import 'package:dental_trait_recorder/data/local_store.dart';
import 'package:dental_trait_recorder/data/model.dart';

/// Made-up data for the guide: 8 individuals and 3 isolated teeth of a cemetery that does not exist.
Future<LocalStore> demoProject(Directory dir, Catalog c) async {
  final s = await LocalStore.create(File('${dir.path}/Demo necropolis.sqlite'),
      name: 'Demo necropolis', observer: 'AB', labels: defaultLabels());
  final ids = {for (final l in await s.labels()) l.name: l.id};
  final r = Random(7);
  Map<String, Object> scores(Jaw jaw, ToothType type) => {
        for (final t in c.traitsFor(Dentition.permanent, jaw, type))
          if (t.level == TraitLevel.tooth && r.nextDouble() < 0.8)
            t.id: r.nextDouble() < 0.12 ? notObservable : t.grades[r.nextInt(t.grades.length)].code,
      };
  Future<void> tooth(String unit, Jaw jaw, Side side, ToothType type) => s.addTooth(Tooth(
      id: '', unitId: unit, dentition: Dentition.permanent, jaw: jaw, side: side, type: type,
      labels: {ids['Wear']!: '${1 + r.nextInt(5)}'}, scores: scores(jaw, type)));
  for (var i = 1; i <= 8; i++) {
    final u = await s.addUnit(UnitKind.individual, 'T1-0$i', labels: {
      ids['Site']!: i <= 5 ? 'North sector' : 'South sector',
      ids['Sex']!: i.isEven ? 'F' : 'M',
      ids['Age group']!: i % 3 == 0 ? 'Middle adult' : 'Young adult',
    });
    for (final type in [ToothType.i1, ToothType.m1, if (i % 3 == 0) ToothType.p3]) {
      await tooth(u.id, Jaw.upper, i.isEven ? Side.left : Side.right, type);
      if (type != ToothType.i1) await tooth(u.id, Jaw.lower, Side.right, type);
    }
    if (i == 4) {
      await s.saveUnit((await s.unitById(u.id))!.copyWith(
          scores: {'palatine_torus': 1, 'rocker_jaw': 0},
          absent: const [AbsentTooth(Jaw.upper, Side.right, ToothType.m3)]));
    }
  }
  for (final (code, type) in [('D-001', ToothType.m1), ('D-002', ToothType.c), ('D-003', ToothType.m2)]) {
    final u = await s.addUnit(UnitKind.isolated, code, labels: {ids['Site']!: 'North sector'});
    await tooth(u.id, Jaw.upper, Side.left, type);
  }
  return s;
}
