import 'dart:io';

import 'package:dental_trait_recorder/catalog/catalog.dart';
import 'package:dental_trait_recorder/catalog/teeth.dart';
import 'package:dental_trait_recorder/data/local_store.dart';
import 'package:dental_trait_recorder/data/model.dart';
import 'package:dental_trait_recorder/export/excel_export.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:xml/xml.dart';

import '../support/xlsx_reader.dart';

void main() {
  final catalog = Catalog.fromJson(File('assets/traits/traits.json').readAsStringSync());
  late Directory dir;
  late LocalStore s;
  late XlsxContent x;

  setUpAll(() async {
    dir = Directory.systemTemp.createTempSync('dtr_xlsx');
    s = await LocalStore.create(File('${dir.path}/p.sqlite'), name: 'Necropolis', observer: 'AE', labels: const [
      LabelDef(id: 'site', name: 'Site', level: LabelLevel.individual),
      LabelDef(id: 'wear', name: 'Wear', level: LabelLevel.tooth),
    ]);
    final a = await s.addUnit(UnitKind.individual, 'UE-1', labels: {'site': 'North'});
    final b = await s.addUnit(UnitKind.individual, 'UE-2', labels: {'site': 'South'});
    final iso = await s.addUnit(UnitKind.isolated, 'D-0231', labels: {'site': 'North'});
    await s.saveUnit(a.copyWith(scores: {'palatine_torus': 2}, absent: const [AbsentTooth(Jaw.upper, Side.right, ToothType.p4)]));
    Tooth t(String u, Jaw j, Side sd, ToothType ty, Map<String, Object> sc) =>
        Tooth(id: '', unitId: u, dentition: Dentition.permanent, jaw: j, side: sd, type: ty, scores: sc, labels: {'wear': '3'});
    await s.addTooth(t(a.id, Jaw.upper, Side.right, ToothType.m1, {'carabelli': 5, 'hypocone': 'NO'}));
    await s.addTooth(t(a.id, Jaw.upper, Side.left, ToothType.m2, {'hypocone': 4}));
    await s.addTooth(t(b.id, Jaw.upper, Side.right, ToothType.m2, {'hypocone': 2}));
    await s.addTooth(t(a.id, Jaw.lower, Side.left, ToothType.p4, {'lingual_cusp_variation': 7}));
    await s.addTooth(t(iso.id, Jaw.upper, Side.left, ToothType.m1, {'carabelli': 3}));
    final bytes = await buildWorkbook(s, catalog, appVersion: '0.1.0', now: DateTime(2026, 12, 11));
    x = readXlsx(bytes);
    final sample = Platform.environment['DTR_SAMPLE'];
    if (sample != null) File(sample).writeAsBytesSync(bytes);
  });

  tearDownAll(() async {
    await s.close();
    dir.deleteSync(recursive: true);
  });

  List<String> header(String sheet, [int row = 0]) => x.sheets[sheet]![row];
  String cell(String sheet, int row, String column, {int headerRow = 0}) {
    final c = header(sheet, headerRow).indexOf(column);
    expect(c, greaterThanOrEqualTo(0), reason: '$sheet has no column $column');
    final r = x.sheets[sheet]![row];
    return c < r.length ? r[c] : '';
  }

  int rowOf(String sheet, String id, {int col = 0}) => x.sheets[sheet]!.indexWhere((r) => r.length > col && r[col] == id);

  test('sheet order', () {
    expect(x.sheets.keys, ['Teeth', 'Individuals', 'Breakpoints', 'Presence', 'Summary', 'Coding', 'Info']);
  });

  test('Teeth sheet', () {
    final rows = x.sheets['Teeth']!;
    final r = rows.indexWhere((row) => row.contains('UE-1') && row.contains('M1'));
    expect(cell('Teeth', r, 'Unit'), 'Individual');
    expect(cell('Teeth', r, 'Site'), 'North');
    expect(cell('Teeth', r, 'Jaw'), 'Upper');
    expect(cell('Teeth', r, 'FDI'), '16');
    expect(cell('Teeth', r, 'Wear'), '3');
    expect(cell('Teeth', r, 'Observer'), 'AE');
    expect(cell('Teeth', r, "Carabelli's trait"), '5');
    expect(cell('Teeth', r, 'Hypocone'), 'NA');
    expect(cell('Teeth', r, 'Winging'), '');
    final iso = rows.indexWhere((row) => row.contains('D-0231'));
    expect(cell('Teeth', iso, 'Unit'), 'Isolated');
    final lp = rows.indexWhere((row) => row.contains('P4'));
    expect(cell('Teeth', lp, 'Lingual cusp count'), '2');
  });

  test('Individuals sheet', () {
    final r = rowOf('Individuals', 'UE-1');
    expect(cell('Individuals', r, "UM1 Carabelli's trait"), '5');
    expect(cell('Individuals', r, 'UM2 Hypocone'), '4');
    expect(cell('Individuals', r, 'UM1 Hypocone'), 'NA');
    expect(cell('Individuals', r, 'Palatine torus'), '2');
    expect(cell('Individuals', r, 'Congenitally absent'), 'UP4 R');
    expect(cell('Individuals', r, 'LP4 Lingual cusp count'), '2');
    expect(rowOf('Individuals', 'D-0231'), -1);
  });

  test('Breakpoints sheet', () {
    final rows = x.sheets['Breakpoints']!;
    expect(rows[0].take(2), ['Active preset', 'Irish et al. 2020']);
    final h = rows.indexWhere((r) => r.isNotEmpty && r[0] == 'Trait');
    final r = rows.indexWhere((r) => r.isNotEmpty && r[0] == 'Hypocone');
    expect(rows[r].sublist(1, 4), ['UM2', '3,4,5,6', '3,4,5,6']);
    expect(cell('Breakpoints', r, 'Active', headerRow: h), '3,4,5,6');
    final m = rows.indexWhere((r) => r.isNotEmpty && r[0] == 'Metacone');
    expect(cell('Breakpoints', m, 'Status', headerRow: h), 'not defined');
    expect(x.rawSheets['Breakpoints'], contains('dataValidation'));
  });

  test('custom breakpoints are text, so 2,3 is not the number 2.3 where the comma is decimal', () {
    final cell = XmlDocument.parse(x.rawSheets['Breakpoints']!)
        .findAllElements('c')
        .firstWhere((c) => c.getAttribute('r') == 'D4');
    final xfs = XmlDocument.parse(x.styles).findAllElements('cellXfs').single.findElements('xf').toList();
    expect(xfs[int.parse(cell.getAttribute('s')!)].getAttribute('numFmtId'), '49');
  });

  test('Presence sheet has formulas with cached values', () {
    final a = rowOf('Presence', 'UE-1');
    final b = rowOf('Presence', 'UE-2');
    expect(cell('Presence', a, 'UM2 Hypocone'), '1');
    expect(cell('Presence', b, 'UM2 Hypocone'), '0');
    expect(cell('Presence', a, "UM1 Carabelli's trait"), '1');
    expect(cell('Presence', b, "UM1 Carabelli's trait"), '');
    final raw = x.rawSheets['Presence']!;
    expect(raw, contains('<f>'));
    expect(raw, isNot(contains('<f>=')));
    expect(RegExp(r'<f>[^<]*SEARCH[^<]*</f><v>1</v>').hasMatch(raw), isTrue);
  });

  test('Summary, Coding and Info', () {
    final sum = x.sheets['Summary']!;
    expect(sum.any((r) => r.contains('Teeth with at least one scored trait')), isTrue);
    final h = sum.indexWhere((r) => r.length > 1 && r[0] == 'Trait' && r[1] == 'Key tooth');
    final hy = sum.indexWhere((r) => r.length > 1 && r[0] == 'Hypocone' && r[1] == 'UM2');
    expect(hy, greaterThan(h));
    expect(cell('Summary', hy, 'N', headerRow: h), '2');
    expect(cell('Summary', hy, 'Present', headerRow: h), '1');

    final coding = x.sheets['Coding']!;
    expect(coding.any((r) => r.length > 3 && r[0] == 'Hypocone' && r[1] == '3.5' && r[2] == '4' && r[3] == 'non-integer grade'),
        isTrue);
    expect(coding.any((r) => r.isNotEmpty && r[0] == 'Shoveling'), isFalse);

    final info = x.sheets['Info']!.expand((r) => r).join('\n');
    expect(info, contains('Irish et al. 2020'));
    expect(info, contains('How to cite'));
    expect(info, contains('Dental Trait Recorder (version 0.1.0)'));
  });

  test('grouped summary matches label values exactly, whatever they contain', () async {
    final d2 = Directory.systemTemp.createTempSync('dtr_xlsx_g');
    final g = await LocalStore.create(File('${d2.path}/g.sqlite'), name: 'G', observer: 'AE', labels: const [
      LabelDef(id: 'site', name: 'Site', level: LabelLevel.individual),
    ]);
    Tooth t(String u, int code) => Tooth(
        id: '', unitId: u, dentition: Dentition.permanent, jaw: Jaw.upper, side: Side.right, type: ToothType.m2,
        scores: {'hypocone': code});
    final a = await g.addUnit(UnitKind.individual, 'A', labels: {'site': 'Cova*'});
    final b = await g.addUnit(UnitKind.individual, 'B', labels: {'site': 'Cova "Fosca"'});
    final c = await g.addUnit(UnitKind.individual, 'C', labels: {'site': 'cova*'});
    await g.addTooth(t(a.id, 4));
    await g.addTooth(t(b.id, 4));
    await g.addTooth(t(c.id, 2));
    final bytes = await buildWorkbook(g, catalog, groupByLabelId: 'site', appVersion: '0.1.0');
    final sample = Platform.environment['DTR_GROUP_SAMPLE'];
    if (sample != null) File(sample).writeAsBytesSync(bytes);
    final x = readXlsx(bytes);
    await g.close();
    d2.deleteSync(recursive: true);

    final raw = x.rawSheets['Summary']!;
    expect(raw, isNot(contains('COUNTIFS')));
    expect(raw, contains('EXACT('));
    final rows = x.sheets['Summary']!;
    int nFor(String group) {
      final start = rows.indexWhere((r) => r.length > 2 && r[0] == 'Group' && r[2] == group);
      final hy = rows.indexWhere((r) => r.length > 2 && r[0] == 'Hypocone' && r[1] == 'UM2', start);
      return int.parse(rows[hy][2]);
    }

    expect(nFor('Cova*'), 1);
    expect(nFor('cova*'), 1);
    expect(nFor('Cova "Fosca"'), 1);
  });
}
