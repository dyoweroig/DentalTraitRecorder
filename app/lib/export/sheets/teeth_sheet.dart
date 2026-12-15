import 'package:syncfusion_flutter_xlsio/xlsio.dart';

import '../../analysis/individual_count.dart';
import '../../catalog/teeth.dart';
import '../../data/model.dart';
import 'common.dart';

/// One row per tooth, with every score as recorded.
void writeTeethSheet(Worksheet sheet, ExportData d) {
  final traits = d.toothTraits;
  final header = [
    'Unit', 'ID', for (final l in d.individualLabels) l.name, 'Dentition', 'Jaw', 'Side', 'Tooth', 'FDI',
    'Inventory no.', for (final l in d.toothLabels) l.name, 'Observer', for (final t in traits) t.name,
    'Lingual cusp count',
  ];
  putRow(sheet, 1, header);
  boldRow(sheet, 1, header.length);
  final teeth = [...d.teeth]..sort((a, b) {
      final ua = d.unitById[a.unitId]?.code ?? '', ub = d.unitById[b.unitId]?.code ?? '';
      return ua != ub ? ua.compareTo(ub) : a.type.index.compareTo(b.type.index);
    });
  var row = 2;
  for (final t in teeth) {
    final u = d.unitById[t.unitId];
    if (u == null) continue;
    final applicable = {for (final x in d.catalog.traitsFor(t.dentition, t.jaw, t.type)) x.id};
    final lcv = t.scores['lingual_cusp_variation'];
    putRow(sheet, row++, [
      u.kind == UnitKind.individual ? 'Individual' : 'Isolated',
      u.code,
      for (final l in d.individualLabels) u.labels[l.id],
      dentitionName(t.dentition),
      jawName(t.jaw),
      sideName(t.side),
      t.type.label,
      fdi(t.dentition, t.jaw, t.side, t.type),
      t.inventoryNo,
      for (final l in d.toothLabels) t.labels[l.id],
      t.createdBy,
      for (final x in traits) applicable.contains(x.id) ? scoreCell(t.scores[x.id]) : null,
      lcv is int ? lingualCuspCount(lcv) : null,
    ]);
  }
  sheet.getRangeByName('C2').freezePanes();
  sheet.autoFilters.filterRange = sheet.getRangeByIndex(1, 1, row - 1 < 1 ? 1 : row - 1, header.length);
}
