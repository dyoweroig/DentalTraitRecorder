import '../../app_info.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart';

import 'common.dart';

/// How to read the workbook: rules, presets, code legend and citation.
void writeInfoSheet(Worksheet sheet, ExportData d) {
  final observers = {for (final t in d.teeth) t.createdBy}..remove('');
  final rows = <List<Object?>>[
    ['Dental Trait Recorder', 'version ${d.appVersion}'],
    ['Project', d.projectName],
    ['Exported', DateFormat('yyyy-MM-dd HH:mm').format(d.now)],
    ['Observers', (observers.toList()..sort()).join(', ')],
    [],
    ['Rules'],
    ['NA', 'Not observable.'],
    ['Empty cell', 'The trait does not apply to that tooth, or it was not scored.'],
    ['Individual count', 'Individuals holds the highest code of the same tooth type across the right side, the left side and teeth with unknown side.'],
    ['Nominal traits', 'Interruption groove, Groove pattern and Upper lateral incisor variants have no order: the right side is used, then the left, then the tooth with unknown side.'],
    ['Jaw unknown', 'A tooth recorded with unknown jaw counts for traits that exist in one jaw only. For traits found in both jaws its score stays in Teeth and is left out of Individuals, Presence and Summary.'],
    ['Codes', 'Every value is a whole-number code. The Coding sheet lists each code that differs from the published grade (3.5 → 4, 1A → 2, T → 1 …).'],
    ['Lingual cusp count', 'Derived from the lingual cusp plaque grade: 0–1 → 1 cusp, 2–7 → 2 cusps, 8–9 → 3 cusps.'],
    [],
    ['Breakpoints'],
    ['Irish et al. 2020', 'Irish, J. D., et al. (2020), Table 3, converted to the codes of this file. Default preset.'],
    ['Custom', 'Starts as a copy of Irish et al. 2020. Choose Custom in Breakpoints!B1 and edit column D.'],
    ['Presence', 'Presence and Summary are formulas: they follow the active preset. The values saved in the file were computed with Irish et al. 2020.'],
    [],
    ['How to cite', citation(d.appVersion)],
    [],
    ['Code legend'],
    ['Trait', 'Code', 'Grade', 'Definition'],
    for (final t in d.catalog.traits)
      for (final g in t.grades) [t.name, g.code, g.grade, g.definition],
  ];
  for (var i = 0; i < rows.length; i++) {
    putRow(sheet, i + 1, rows[i]);
  }
  for (final i in [1, 6, 15, 22, 23]) {
    sheet.getRangeByIndex(i, 1).cellStyle.bold = true;
  }
  sheet.getRangeByIndex(1, 1, rows.length, 1).autoFitColumns();
}
