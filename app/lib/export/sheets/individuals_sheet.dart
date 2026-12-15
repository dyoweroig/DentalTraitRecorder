import 'package:syncfusion_flutter_xlsio/xlsio.dart';

import '../../analysis/individual_count.dart';
import '../../catalog/catalog.dart';
import 'common.dart';

/// Column headers of the Individuals sheet, in order, with the key of each value in an individual row.
/// A key of `lcc:<slot>` is the lingual cusp count of that slot.
List<(String header, String key)> individualColumns(ExportData d) {
  final cols = <(String, String)>[];
  for (final t in d.catalog.individualTraits) {
    cols.add((t.name, t.id));
  }
  for (final t in d.toothTraits) {
    for (final slot in t.applies) {
      cols.add((slotHeader(t, slot), '$slot ${t.id}'));
    }
    if (t.id == 'lingual_cusp_variation') {
      for (final slot in t.applies) {
        cols.add(('$slot Lingual cusp count', 'lcc:$slot'));
      }
    }
  }
  return cols;
}

/// First column of the trait values (after ID, labels and Congenitally absent).
int individualValuesStart(ExportData d) => 2 + d.individualLabels.length + 1;

/// One row per individual: the individual count of each trait and tooth.
void writeIndividualsSheet(Worksheet sheet, ExportData d) {
  final cols = individualColumns(d);
  final header = ['ID', for (final l in d.individualLabels) l.name, 'Congenitally absent', for (final c in cols) c.$1];
  putRow(sheet, 1, header);
  boldRow(sheet, 1, header.length);
  for (var i = 0; i < d.individuals.length; i++) {
    final u = d.individuals[i];
    final r = d.individualRows[i];
    Cell value(String key) {
      if (!key.startsWith('lcc:')) return r[key];
      final v = r['${key.substring(4)} lingual_cusp_variation'];
      return v is int ? lingualCuspCount(v) : v;
    }

    putRow(sheet, i + 2, [
      u.code,
      for (final l in d.individualLabels) u.labels[l.id],
      u.absent.map((a) => a.label).join('; '),
      for (final c in cols) value(c.$2),
    ]);
  }
  sheet.getRangeByName('B2').freezePanes();
}

/// Column letter in the Individuals sheet holding [t] at [slot] (`—` for individual-level traits).
String individualColumnOf(ExportData d, Trait t, String slot) {
  final key = slot == '—' ? t.id : '$slot ${t.id}';
  final i = individualColumns(d).indexWhere((c) => c.$2 == key);
  return col(individualValuesStart(d) + i);
}
