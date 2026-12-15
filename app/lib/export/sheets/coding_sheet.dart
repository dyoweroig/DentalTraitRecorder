import 'package:syncfusion_flutter_xlsio/xlsio.dart';

import 'common.dart';

/// Every grade whose code in this file differs from the published grade, or whose scale is nominal.
void writeCodingSheet(Worksheet sheet, ExportData d) {
  final header = ['Trait', 'Published grade', 'Code in this file', 'Why', 'Source'];
  putRow(sheet, 1, header);
  boldRow(sheet, 1, header.length);
  var row = 2;
  for (final t in d.catalog.traits.where((t) => t.renumbered)) {
    for (final g in t.grades) {
      final asInt = int.tryParse(g.grade);
      final why = asInt == g.code
          ? 'unchanged'
          : asInt != null
              ? 'shifted by a non-integer grade'
              : (t.nominal ? 'nominal categories' : 'non-integer grade');
      putRow(sheet, row++, [t.name, g.grade, g.code, why, t.source]);
    }
  }
  sheet.getRangeByIndex(1, 1, row, header.length).autoFitColumns();
}
