import 'dart:convert';
import 'dart:io';

import 'package:dental_trait_recorder/main.dart';
import 'package:dental_trait_recorder/state/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('dtr_home'));
  tearDown(() => dir.deleteSync(recursive: true));

  Widget app() => ProviderScope(
        overrides: [projectsDirProvider.overrideWith((ref) async => dir)],
        child: const DtrApp(),
      );

  testWidgets('empty home offers a new project', (tester) async {
    SharedPreferences.setMockInitialValues({'observer': 'AE', 'backup_daily': false, 'tips_on': false});
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('Dental Trait Recorder'), findsWidgets);
    expect(find.text('No projects yet'), findsOneWidget);
    expect(find.text('New project'), findsOneWidget);
  });

  testWidgets('recent projects are listed', (tester) async {
    SharedPreferences.setMockInitialValues({
      'tips_on': false,
      'observer': 'AE',
      'recent_projects': [
        jsonEncode({'path': '${dir.path}/a.sqlite', 'name': 'Site A', 'openedAt': '2026-12-11T10:00:00.000'})
      ],
    });
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('Site A'), findsOneWidget);
  });

  testWidgets('asks for the observer on first run', (tester) async {
    SharedPreferences.setMockInitialValues({'tips_on': false});
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('Who is observing?'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('observer-id')), 'AE');
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect((await SharedPreferences.getInstance()).getString('observer'), 'AE');
  });

  testWidgets('a file that is not a project is refused with a message, and Home goes on working', (tester) async {
    final bad = File('${dir.path}/a.sqlite')..writeAsStringSync('not a project');
    SharedPreferences.setMockInitialValues({
      'tips_on': false,
      'observer': 'AE',
      'recent_projects': [
        jsonEncode({'path': bad.path, 'name': 'Site A', 'openedAt': '2026-12-11T10:00:00.000'})
      ],
    });
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Site A'));
    await tester.pumpAndSettle();
    expect(find.text('This file is not a Dental Trait Recorder project, or it is damaged.'), findsOneWidget);
    expect(find.text('New project'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
