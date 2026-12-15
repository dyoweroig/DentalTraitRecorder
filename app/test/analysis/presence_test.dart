import 'package:dental_trait_recorder/analysis/presence.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('presence against a list of present codes', () {
    expect(presence(4, [3, 4, 5, 6]), 1);
    expect(presence(2, [3, 4, 5, 6]), 0);
    expect(presence('NA', [1]), 'NA');
    expect(presence(null, [1]), isNull);
    expect(presence(3, []), isNull);
  });

  test('codes list text', () {
    expect(codesText([3, 4, 5, 6]), '3,4,5,6');
    expect(parseCodes(' 1, 3 ,x'), [1, 3]);
  });
}
