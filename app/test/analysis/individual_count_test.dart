import 'package:dental_trait_recorder/analysis/individual_count.dart';
import 'package:dental_trait_recorder/catalog/teeth.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

void main() {
  final u = individual('UE-1', scores: {'palatine_torus': 2});

  test('highest code across sides', () {
    final row = individualRow(catalog, u, [
      tooth('UE-1', Jaw.upper, Side.right, ToothType.m1, {'carabelli': 3}),
      tooth('UE-1', Jaw.upper, Side.left, ToothType.m1, {'carabelli': 5}),
    ]);
    expect(row['UM1 carabelli'], 5);
    expect(row['palatine_torus'], 2);
    expect(row.containsKey('UM2 carabelli'), isTrue);
    expect(row['UM2 carabelli'], isNull);
  });

  test('all not observable gives NA, a code beats NA', () {
    var row = individualRow(catalog, u, [
      tooth('UE-1', Jaw.upper, Side.right, ToothType.m1, {'carabelli': 'NO'}),
      tooth('UE-1', Jaw.upper, Side.left, ToothType.m1, {'carabelli': 'NO'}),
    ]);
    expect(row['UM1 carabelli'], 'NA');
    row = individualRow(catalog, u, [
      tooth('UE-1', Jaw.upper, Side.right, ToothType.m1, {'carabelli': 'NO'}),
      tooth('UE-1', Jaw.upper, Side.left, ToothType.m1, {'carabelli': 0}),
    ]);
    expect(row['UM1 carabelli'], 0);
  });

  test('jaw unknown counts only for single-jaw traits', () {
    final row = individualRow(catalog, u, [
      tooth('UE-1', Jaw.unknown, Side.right, ToothType.m1, {'protostylid': 4, 'enamel_extension': 2}),
    ]);
    expect(row['LM1 protostylid'], 4);
    expect(row['UM1 enamel_extension'], isNull);
    expect(row['LM1 enamel_extension'], isNull);
  });

  test('nominal traits take the right side, then left, then unknown', () {
    var row = individualRow(catalog, u, [
      tooth('UE-1', Jaw.lower, Side.left, ToothType.m2, {'groove_pattern': 2}),
      tooth('UE-1', Jaw.lower, Side.right, ToothType.m2, {'groove_pattern': 1}),
    ]);
    expect(row['LM2 groove_pattern'], 1);
    row = individualRow(catalog, u, [
      tooth('UE-1', Jaw.lower, Side.right, ToothType.m2, {'groove_pattern': 'NO'}),
      tooth('UE-1', Jaw.lower, Side.unknown, ToothType.m2, {'groove_pattern': 3}),
      tooth('UE-1', Jaw.lower, Side.left, ToothType.m2, {'groove_pattern': 2}),
    ]);
    expect(row['LM2 groove_pattern'], 2);
  });

  test('deciduous teeth are ignored', () {
    final row = individualRow(catalog, u, [
      tooth('UE-1', Jaw.upper, Side.right, ToothType.m1, {'carabelli': 4}, dentition: Dentition.deciduous),
    ]);
    expect(row['UM1 carabelli'], isNull);
  });

  test('lingual cusp count', () {
    expect(lingualCuspCount(0), 1);
    expect(lingualCuspCount(1), 1);
    expect(lingualCuspCount(2), 2);
    expect(lingualCuspCount(7), 2);
    expect(lingualCuspCount(9), 3);
  });
}
