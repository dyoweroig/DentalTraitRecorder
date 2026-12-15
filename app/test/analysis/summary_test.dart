import 'package:dental_trait_recorder/analysis/summary.dart';
import 'package:dental_trait_recorder/catalog/teeth.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

void main() {
  test('summary counts teeth, units and grades', () {
    final units = [individual('A'), individual('B'), isolated('D-1')];
    final teeth = [
      tooth('A', Jaw.upper, Side.right, ToothType.m1, {'carabelli': 3}),
      tooth('A', Jaw.upper, Side.left, ToothType.m1, {'carabelli': 5}),
      tooth('B', Jaw.upper, Side.right, ToothType.m1, {'carabelli': 'NO'}),
      tooth('D-1', Jaw.upper, Side.left, ToothType.m1, {'carabelli': 5}),
    ];
    final s = summarize(catalog, units, teeth);
    expect(s.teeth, 4);
    expect(s.individuals, 2);
    expect(s.isolated, 1);
    expect(s.teethWithScore, 3);

    final perTooth = s.perTooth.firstWhere((x) => x.traitId == 'carabelli' && x.tooth == 'UM1');
    expect(perTooth.n, 3);
    expect(perTooth.byCode, {3: 1, 5: 2});

    final perInd = s.perIndividual.firstWhere((x) => x.traitId == 'carabelli' && x.tooth == 'UM1');
    expect(perInd.n, 1); // A only: B is NA, D-1 is isolated
    expect(perInd.byCode, {5: 1});
  });
}
