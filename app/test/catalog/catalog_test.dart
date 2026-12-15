import 'dart:io';

import 'package:dental_trait_recorder/catalog/catalog.dart';
import 'package:dental_trait_recorder/catalog/teeth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final c = Catalog.fromJson(File('assets/traits/traits.json').readAsStringSync());
  Set<String> ids(Jaw j, ToothType t) => c.traitsFor(Dentition.permanent, j, t).map((x) => x.id).toSet();

  test('loads every trait', () {
    expect(c.traits, hasLength(47));
    expect(c.traits.first.id, 'winging');
  });

  test('traitsFor picks the traits of each tooth', () {
    expect(ids(Jaw.upper, ToothType.i1), containsAll({'winging', 'shoveling', 'midline_diastema'}));
    expect(ids(Jaw.upper, ToothType.i2), isNot(contains('winging')));
    expect(ids(Jaw.upper, ToothType.i1), isNot(contains('protostylid')));
    expect(ids(Jaw.lower, ToothType.m1), containsAll({'protostylid', 'deflecting_wrinkle', 'enamel_extension'}));
    expect(ids(Jaw.upper, ToothType.p3), contains('up_root_number'));
    expect(ids(Jaw.unknown, ToothType.m3), containsAll({'parastyle', 'torsomolar_angle'}));
    expect(c.traitsFor(Dentition.deciduous, Jaw.upper, ToothType.dm2), isEmpty);
  });

  test('individual traits, jaws and grades', () {
    expect(c.individualTraits.map((t) => t.id), ['palatine_torus', 'mandibular_torus', 'rocker_jaw']);
    expect(c.bothJaws(c.byId('shoveling')), isFalse);
    expect(c.bothJaws(c.byId('enamel_extension')), isTrue);
    final h = c.byId('hypocone');
    expect(h.gradeFor(4)!.label, '4 = 3.5');
    expect(h.maxCode, 6);
    expect(h.irish2020, {'UM2': [3, 4, 5, 6]});
    expect(h.renumbered, isTrue);
    expect(c.byId('groove_pattern').nominal, isTrue);
    expect(h.grades.first.svg, 'assets/traits/svg/hypocone__0.svg');
  });
}
