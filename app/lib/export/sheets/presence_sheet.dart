import 'package:syncfusion_flutter_xlsio/xlsio.dart';

import '../../analysis/presence.dart';
import 'breakpoints_sheet.dart';
import 'common.dart';
import 'individuals_sheet.dart';

/// Column letter in the Presence sheet of each breakpoint row, in the same order.
String presenceColumn(int index) => col(2 + index);

/// 1/0 per individual and trait × key tooth, computed by formula from Individuals and Breakpoints.
void writePresenceSheet(Worksheet sheet, ExportData d) {
  final rows = breakpointRows(d);
  putRow(sheet, 1, ['ID', for (final b in rows) slotHeader(b.trait, b.keyTooth)]);
  boldRow(sheet, 1, rows.length + 1);
  for (var i = 0; i < d.individuals.length; i++) {
    final r = i + 2;
    put(sheet, r, 1, d.individuals[i].code);
    for (var j = 0; j < rows.length; j++) {
      final b = rows[j];
      final src = 'Individuals!${individualColumnOf(d, b.trait, b.keyTooth)}$r';
      final act = b.activeRef;
      final f = '=IF($src="","",IF($src="NA","NA",IF($act="","",'
          'IF(ISNUMBER(SEARCH(","&$src&",",","&SUBSTITUTE($act," ","")&",")),1,0))))';
      final key = b.keyTooth == '—' ? b.trait.id : '${b.keyTooth} ${b.trait.id}';
      putFormula(sheet, r, 2 + j, f, presence(d.individualRows[i][key], b.irish));
    }
  }
  sheet.getRangeByName('B2').freezePanes();
}
