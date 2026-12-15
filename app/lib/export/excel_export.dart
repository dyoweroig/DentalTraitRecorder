import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';

import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart';

import '../catalog/catalog.dart';
import '../data/files.dart';
import '../data/local_store.dart';
import 'sheets/breakpoints_sheet.dart';
import 'sheets/coding_sheet.dart';
import 'sheets/common.dart';
import 'sheets/individuals_sheet.dart';
import 'sheets/info_sheet.dart';
import 'sheets/presence_sheet.dart';
import 'sheets/summary_sheet.dart';
import 'sheets/teeth_sheet.dart';

/// The analysis workbook: Teeth, Individuals, Breakpoints, Presence, Summary, Coding, Info.
Future<List<int>> buildWorkbook(LocalStore s, Catalog c,
    {String? groupByLabelId, required String appVersion, DateTime? now}) async {
  final d = ExportData(
    projectName: s.projectName,
    catalog: c,
    labels: await s.labels(),
    units: await s.units(),
    teeth: await s.allTeeth(),
    appVersion: appVersion,
    now: now ?? DateTime.now(),
    groupByLabelId: groupByLabelId,
  );
  final wb = Workbook(7);
  try {
    const names = ['Teeth', 'Individuals', 'Breakpoints', 'Presence', 'Summary', 'Coding', 'Info'];
    for (var i = 0; i < names.length; i++) {
      wb.worksheets[i].name = names[i];
    }
    writeTeethSheet(wb.worksheets[0], d);
    writeIndividualsSheet(wb.worksheets[1], d);
    writeBreakpointsSheet(wb.worksheets[2], d);
    writePresenceSheet(wb.worksheets[3], d);
    writeSummarySheet(wb.worksheets[4], d);
    writeCodingSheet(wb.worksheets[5], d);
    writeInfoSheet(wb.worksheets[6], d);
    return tidyXlsx(wb.saveAsStream());
  } finally {
    wb.dispose();
  }
}

/// Writes the workbook into [dir] as `<project> <yyyy-MM-dd>.xlsx` (never overwriting) and returns it.
Future<File> exportWorkbook(LocalStore s, Catalog c, Directory dir,
    {String? groupByLabelId, required String appVersion, DateTime? now}) async {
  final when = now ?? DateTime.now();
  final bytes = await buildWorkbook(s, c, groupByLabelId: groupByLabelId, appVersion: appVersion, now: when);
  final f = freeFile(dir.path, '${s.projectName} ${DateFormat('yyyy-MM-dd').format(when)}', 'xlsx');
  await f.writeAsBytes(bytes, flush: true);
  return f;
}

/// Fixes what XlsIO writes so every reader gets the same file: formulas without the leading `=` (as the
/// format requires), whole numbers as `16` rather than `16.0`, and a request that Excel recalculates on opening.
List<int> tidyXlsx(List<int> bytes) {
  final input = ZipDecoder().decodeBytes(bytes);
  final out = Archive();
  for (final f in input.files) {
    if (!f.isFile) continue;
    var data = f.content as List<int>;
    if (f.name.startsWith('xl/worksheets/') && f.name.endsWith('.xml')) {
      final xml = utf8
          .decode(data)
          .replaceAll('<f>=', '<f>')
          .replaceAllMapped(RegExp(r'<v>(-?\d+)\.0</v>'), (m) => '<v>${m[1]}</v>');
      data = utf8.encode(xml);
    } else if (f.name == 'xl/workbook.xml') {
      var xml = utf8.decode(data);
      xml = xml.contains('<calcPr')
          ? xml.replaceFirst('<calcPr', '<calcPr fullCalcOnLoad="1"')
          : xml.replaceFirst('</workbook>', '<calcPr fullCalcOnLoad="1"/></workbook>');
      data = utf8.encode(xml);
    }
    out.addFile(ArchiveFile(f.name, data.length, data));
  }
  return ZipEncoder().encode(out);
}
