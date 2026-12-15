import 'package:dental_trait_recorder/catalog/teeth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fdi numbers', () {
    expect(fdi(Dentition.permanent, Jaw.upper, Side.right, ToothType.m1), 16);
    expect(fdi(Dentition.permanent, Jaw.upper, Side.left, ToothType.i1), 21);
    expect(fdi(Dentition.permanent, Jaw.lower, Side.left, ToothType.p3), 34);
    expect(fdi(Dentition.permanent, Jaw.lower, Side.right, ToothType.m3), 48);
    expect(fdi(Dentition.deciduous, Jaw.lower, Side.right, ToothType.dm2), 85);
    expect(fdi(Dentition.deciduous, Jaw.upper, Side.left, ToothType.dc), 63);
    expect(fdi(Dentition.permanent, Jaw.unknown, Side.right, ToothType.m1), isNull);
    expect(fdi(Dentition.permanent, Jaw.upper, Side.unknown, ToothType.m1), isNull);
  });

  test('tooth labels', () {
    expect(toothLabel(Jaw.upper, ToothType.i1), 'UI1');
    expect(toothLabel(Jaw.lower, ToothType.p3), 'LP3');
    expect(toothLabel(Jaw.unknown, ToothType.m2), '?M2');
    expect(ToothType.dm1.label, 'dm1');
    expect(ToothType.dm1.deciduous, isTrue);
    expect(ToothType.c.deciduous, isFalse);
  });
}
