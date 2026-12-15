import 'package:dental_trait_recorder/catalog/teeth.dart';
import 'package:dental_trait_recorder/data/default_labels.dart';
import 'package:dental_trait_recorder/data/model.dart';
import 'package:dental_trait_recorder/ui/conflict_diff.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/ui_harness.dart';

void main() {
  final names = DiffNames(labels: defaultLabels(), catalog: testCatalog);
  const tooth = Tooth(
      id: 't', unitId: 'u', dentition: Dentition.permanent, jaw: Jaw.upper, side: Side.left, type: ToothType.m2);
  const unit = Unit(id: 'u', kind: UnitKind.individual, code: 'UE-1');

  test('a tooth label that differs is shown by its name, with both values', () {
    expect(toothDiff(tooth.copyWith(labels: {'wear': '5'}), tooth.copyWith(labels: {'wear': '1'}), names),
        [(name: 'Wear', mine: '5', theirs: '1')]);
  });

  test('what is equal is left out, and a missing value says so', () {
    expect(
        toothDiff(tooth.copyWith(labels: {'wear': '5', 'notes': 'chipped'}), tooth.copyWith(labels: {'wear': '5'}), names),
        [(name: 'Notes', mine: 'chipped', theirs: 'empty')]);
  });

  test('grade 0, not observable and not scored are told apart', () {
    expect(
        toothDiff(tooth.copyWith(scores: {'hypocone': 0, 'metacone': notObservable}),
            tooth.copyWith(scores: {'metacone': 3}), names),
        [
          (name: 'Hypocone', mine: '0', theirs: 'not scored'),
          (name: 'Metacone', mine: 'not observable', theirs: '3'),
        ]);
  });

  test('a grade is written as in the form', () {
    expect(toothDiff(tooth.copyWith(scores: {'hypocone': 4}), tooth, names),
        [(name: 'Hypocone', mine: '4 = 3.5', theirs: 'not scored')]);
  });

  test('a tooth identified differently is shown', () {
    expect(toothDiff(tooth, tooth.copyWith(side: Side.right, type: ToothType.m3, inventoryNo: '12'), names), [
      (name: 'Side', mine: 'left', theirs: 'right'),
      (name: 'Tooth type', mine: 'M2', theirs: 'M3'),
      (name: 'Inventory number', mine: 'empty', theirs: '12'),
    ]);
  });

  test('a tooth moved to another unit says where it is', () {
    expect(toothDiff(tooth, tooth.copyWith(unitId: 'u2'), names, unitCode: (id) => {'u': 'UE-1'}[id]),
        [(name: 'Belongs to', mine: 'UE-1', theirs: 'another unit')]);
  });

  test('a unit shows its ID, labels and absent teeth', () {
    expect(
        unitDiff(
            unit.copyWith(labels: {'site': 'North'}),
            unit.copyWith(code: 'UE-2', absent: const [AbsentTooth(Jaw.upper, Side.right, ToothType.p4)]),
            names),
        [
          (name: 'ID', mine: 'UE-1', theirs: 'UE-2'),
          (name: 'Site', mine: 'North', theirs: 'empty'),
          (name: 'Congenitally absent', mine: 'none', theirs: 'UP4 R'),
        ]);
  });

  test('absent teeth in another order are not a difference', () {
    const a = AbsentTooth(Jaw.upper, Side.right, ToothType.p4), b = AbsentTooth(Jaw.lower, Side.left, ToothType.m3);
    expect(unitDiff(unit.copyWith(absent: [a, b]), unit.copyWith(absent: [b, a]), names), isEmpty);
  });

  test('a label or trait this device does not know keeps its id', () {
    expect(toothDiff(tooth.copyWith(labels: {'old': 'x'}, scores: {'new_trait': 2}), tooth, names), [
      (name: 'old', mine: 'x', theirs: 'empty'),
      (name: 'new_trait', mine: '2', theirs: 'not scored'),
    ]);
  });
}
