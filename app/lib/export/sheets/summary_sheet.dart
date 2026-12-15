import 'package:syncfusion_flutter_xlsio/xlsio.dart';

import '../../analysis/presence.dart';
import '../../analysis/summary.dart';
import 'breakpoints_sheet.dart';
import 'common.dart';
import 'individuals_sheet.dart';
import 'presence_sheet.dart';

/// Counts, frequencies with the active breakpoint (formulas), and the grade distribution.
void writeSummarySheet(Worksheet sheet, ExportData d) {
  final s = summarize(d.catalog, d.units, d.teeth);
  var row = 1;
  for (final r in [
    ['Project', d.projectName],
    ['Teeth', s.teeth],
    ['Individuals', s.individuals],
    ['Isolated teeth', s.isolated],
    ['Teeth with at least one scored trait', s.teethWithScore],
  ]) {
    putRow(sheet, row++, r);
  }
  row++;

  final last = d.lastIndividualRow;
  final bps = breakpointRows(d);
  final groupLabel = d.groupByLabelId == null
      ? null
      : d.individualLabels.where((l) => l.id == d.groupByLabelId).firstOrNull;

  void table(String? groupValue) {
    final header = ['Trait', 'Key tooth', 'N', 'Present', '%', 'Active breakpoint'];
    final groupRow = row;
    if (groupValue != null) {
      putRow(sheet, row++, ['Group', groupLabel!.name, groupValue]);
      boldRow(sheet, row - 1, 3);
    }
    putRow(sheet, row, header);
    boldRow(sheet, row++, header.length);
    final labelCol = groupLabel == null ? null : col(2 + d.individualLabels.indexOf(groupLabel));
    for (var j = 0; j < bps.length; j++) {
      final b = bps[j];
      final ic = individualColumnOf(d, b.trait, b.keyTooth);
      final pc = presenceColumn(j);
      final key = b.keyTooth == '—' ? b.trait.id : '${b.keyTooth} ${b.trait.id}';
      var n = 0, present = 0;
      for (var i = 0; i < d.individuals.length; i++) {
        if (groupValue != null && (d.individuals[i].labels[groupLabel!.id] ?? '') != groupValue) continue;
        final v = d.individualRows[i][key];
        if (v is int) {
          n++;
          if (presence(v, b.irish) == 1) present++;
        }
      }
      final inds = 'Individuals!\$$ic\$2:\$$ic\$$last';
      final pres = 'Presence!\$$pc\$2:\$$pc\$$last';
      final labels = labelCol == null ? '' : 'Individuals!\$$labelCol\$2:\$$labelCol\$$last';
      putRow(sheet, row, [b.trait.name, b.keyTooth]);
      if (groupValue == null) {
        putFormula(sheet, row, 3, '=COUNT($inds)', n);
        putFormula(sheet, row, 4, '=SUM($pres)', present);
      } else {
        // EXACT against the group cell: no wildcards, quotes or case folding from COUNTIFS criteria.
        final g = '\$C\$$groupRow';
        putFormula(sheet, row, 3, '=SUMPRODUCT(--EXACT($labels,$g),--ISNUMBER($inds))', n);
        putFormula(sheet, row, 4, '=SUMPRODUCT(--EXACT($labels,$g),--($pres=1))', present);
      }
      putFormula(sheet, row, 5, '=IF(OR(C$row=0,${b.activeRef}=""),"",D$row/C$row)',
          n == 0 || b.irish.isEmpty ? '' : present / n);
      sheet.getRangeByIndex(row, 5).numberFormat = '0.0%';
      putFormula(sheet, row, 6, '=${b.activeRef}', codesText(b.irish));
      row++;
    }
    row++;
  }

  table(null);
  if (groupLabel != null) {
    final values = {for (final u in d.individuals) u.labels[groupLabel.id] ?? ''}..remove('');
    for (final v in values.toList()..sort()) {
      table(v);
    }
  }

  putRow(sheet, row, ['Grade distribution']);
  boldRow(sheet, row++, 1);
  const maxCode = 9;
  final header = ['Trait', 'Tooth', 'Counted on', 'N', for (var c = 0; c <= maxCode; c++) 'Code $c'];
  putRow(sheet, row, header);
  boldRow(sheet, row++, header.length);
  final names = {for (final t in d.catalog.traits) t.id: t.name};
  for (final (basis, list) in [('Teeth', s.perTooth), ('Individuals', s.perIndividual)]) {
    for (final x in list.where((x) => x.n > 0)) {
      putRow(sheet, row++, [
        names[x.traitId],
        x.tooth,
        basis,
        x.n,
        for (var c = 0; c <= maxCode; c++) x.byCode[c],
      ]);
    }
  }
  sheet.getRangeByIndex(1, 1, row, 2).autoFitColumns();
}
