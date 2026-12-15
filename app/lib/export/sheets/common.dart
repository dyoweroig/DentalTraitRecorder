import 'package:syncfusion_flutter_xlsio/xlsio.dart';

import '../../analysis/individual_count.dart';
import '../../catalog/catalog.dart';
import '../../catalog/teeth.dart';
import '../../data/model.dart';

/// Everything the sheets need, read once from the store.
class ExportData {
  ExportData({
    required this.projectName,
    required this.catalog,
    required this.labels,
    required this.units,
    required this.teeth,
    required this.appVersion,
    required this.now,
    this.groupByLabelId,
  }) {
    for (final t in teeth) {
      teethByUnit.putIfAbsent(t.unitId, () => []).add(t);
    }
    individuals = units.where((u) => u.kind == UnitKind.individual).toList()
      ..sort((a, b) => a.code.compareTo(b.code));
    individualRows = [for (final u in individuals) individualRow(catalog, u, teethByUnit[u.id] ?? const [])];
  }

  final String projectName;
  final Catalog catalog;
  final List<LabelDef> labels;
  final List<Unit> units;
  final List<Tooth> teeth;
  final String appVersion;
  final DateTime now;
  final String? groupByLabelId;
  final Map<String, List<Tooth>> teethByUnit = {};
  late final List<Unit> individuals;
  late final List<Map<String, Cell>> individualRows;

  late final Map<String, Unit> unitById = {for (final u in units) u.id: u};
  List<LabelDef> get individualLabels => labels.where((l) => l.level == LabelLevel.individual).toList();
  List<LabelDef> get toothLabels => labels.where((l) => l.level == LabelLevel.tooth).toList();
  List<Trait> get toothTraits => catalog.traits.where((t) => t.level == TraitLevel.tooth).toList();

  /// Last data row of the Individuals and Presence sheets (data start at row 2).
  int get lastIndividualRow => individuals.length + 1 < 2 ? 2 : individuals.length + 1;
}

/// Excel column letters for a 1-based index.
String col(int index) {
  var n = index;
  var s = '';
  while (n > 0) {
    final r = (n - 1) % 26;
    s = String.fromCharCode(65 + r) + s;
    n = (n - 1) ~/ 26;
  }
  return s;
}

/// Writes a value: int/double as a number, anything else as text; null and '' leave the cell empty.
void put(Worksheet sheet, int row, int column, Object? value) {
  if (value == null || value == '') return;
  final r = sheet.getRangeByIndex(row, column);
  if (value is int) {
    r.setNumber(value.toDouble());
  } else if (value is double) {
    r.setNumber(value);
  } else {
    r.setText(value.toString());
  }
}

void putRow(Worksheet sheet, int row, List<Object?> values, {int from = 1}) {
  for (var i = 0; i < values.length; i++) {
    put(sheet, row, from + i, values[i]);
  }
}

/// A formula with the value the app computed, so programs that read the file without recalculating it
/// (R, SPSS, pandas) still see the result.
void putFormula(Worksheet sheet, int row, int column, String formula, Object? cached) {
  final r = sheet.getRangeByIndex(row, column)..setFormula(formula);
  if (cached is int) {
    r.setFormulaNumberValue(cached.toDouble());
  } else if (cached is double) {
    r.setFormulaNumberValue(cached);
  } else {
    r.setFormulaStringValue(cached?.toString() ?? '');
  }
}

void boldRow(Worksheet sheet, int row, int columns) {
  if (columns > 0) sheet.getRangeByIndex(row, 1, row, columns).cellStyle.bold = true;
}

String jawName(Jaw j) => switch (j) { Jaw.upper => 'Upper', Jaw.lower => 'Lower', Jaw.unknown => 'Unknown' };
String sideName(Side s) => switch (s) { Side.right => 'Right', Side.left => 'Left', Side.unknown => 'Unknown' };
String dentitionName(Dentition d) => d == Dentition.permanent ? 'Permanent' : 'Deciduous';

/// Header of an Individuals or Presence column: `UM1 Carabelli's trait`, or the name for individual-level traits.
String slotHeader(Trait t, String slot) => slot == '—' ? t.name : '$slot ${t.name}';

/// Text of a stored score for Excel.
Cell scoreCell(Object? v) => v == null ? null : (v is int ? v : 'NA');
