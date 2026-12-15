import 'package:syncfusion_flutter_xlsio/xlsio.dart';

import '../../analysis/presence.dart';
import '../../catalog/catalog.dart';
import 'common.dart';

const presetIrish = 'Irish et al. 2020';
const presetCustom = 'Custom';

/// One breakpoint row: a trait at one key tooth (`—` for traits scored on the individual).
class BreakpointRow {
  BreakpointRow(this.trait, this.keyTooth, this.row);
  final Trait trait;
  final String keyTooth;
  final int row;

  List<int> get irish => trait.irish2020[keyTooth] ?? const [];

  /// Absolute reference to the active present codes, for formulas in other sheets.
  String get activeRef => "Breakpoints!\$E\$$row";
}

const _firstRow = 4;

List<BreakpointRow> breakpointRows(ExportData d) {
  final rows = <BreakpointRow>[];
  var r = _firstRow;
  for (final t in d.catalog.traits) {
    for (final k in t.keyTeeth) {
      rows.add(BreakpointRow(t, k, r++));
    }
  }
  return rows;
}

/// Present codes per trait × key tooth. The preset is chosen in B1; Custom is the only column you may edit.
void writeBreakpointsSheet(Worksheet sheet, ExportData d) {
  putRow(sheet, 1, ['Active preset', presetIrish]);
  sheet.getRangeByName('A1').cellStyle.bold = true;
  final choice = sheet.getRangeByName('B1');
  choice.dataValidation
    ..allowType = ExcelDataValidationType.user
    ..listOfValues = [presetIrish, presetCustom];
  choice.cellStyle
    ..locked = false
    ..backColor = '#F4EEE6';
  putRow(sheet, 2, [
    'Codes listed are counted as present (comma-separated, codes as in the Coding sheet). '
        'Choose the preset in B1, or pick Custom and edit column D.'
  ]);
  final header = ['Trait', 'Key tooth', presetIrish, presetCustom, 'Active', 'Status', 'Scott & Irish (2017)'];
  putRow(sheet, 3, header);
  boldRow(sheet, 3, header.length);
  final rows = breakpointRows(d);
  for (final b in rows) {
    final irish = codesText(b.irish);
    putRow(sheet, b.row, [b.trait.name, b.keyTooth]);
    if (irish.isNotEmpty) sheet.getRangeByIndex(b.row, 3).setText(irish);
    final custom = sheet.getRangeByIndex(b.row, 4);
    if (irish.isNotEmpty) custom.setText(irish);
    custom.cellStyle.locked = false;
    custom.numberFormat = '@'; // typed codes stay text: where the comma is decimal, 2,3 would become a number
    putFormula(sheet, b.row, 5, '=IF(\$B\$1="$presetCustom",IF(D${b.row}="","",D${b.row}),IF(C${b.row}="","",C${b.row}))',
        irish);
    putFormula(sheet, b.row, 6, '=IF(E${b.row}="","not defined","")', irish.isEmpty ? 'not defined' : '');
    put(sheet, b.row, 7, b.trait.bookBreakpoint);
  }
  sheet.getRangeByIndex(3, 1, rows.isEmpty ? 3 : rows.last.row, 6).autoFitColumns();
  sheet.protect('');
}
