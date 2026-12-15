import 'dart:io';

import 'package:dental_trait_recorder/main.dart';
import 'package:dental_trait_recorder/state/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('new project without Period opens its workspace', (tester) async {
    tester.view.physicalSize = const Size(1200, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final dir = Directory.systemTemp.createTempSync('dtr_new');
    SharedPreferences.setMockInitialValues({'observer': 'AE', 'backup_daily': false, 'tips_on': false});
    final container = ProviderContainer(overrides: [projectsDirProvider.overrideWith((ref) async => dir)]);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const DtrApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('New project'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('project-name')), 'Test');
    await tester.tap(find.byKey(const Key('label-period')));
    await tester.pump();
    await tester.runAsync(() async {
      await tester.tap(find.text('Create'));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();

    expect(find.text('Test'), findsWidgets);
    final store = container.read(storeProvider)!;
    final names = await tester.runAsync(() async => (await store.labels()).map((l) => l.name).toList());
    expect(names, isNot(contains('Period')));
    expect(names, contains('Site'));
    expect(store.observer, 'AE');
    await tester.runAsync(store.close);
    dir.deleteSync(recursive: true);
  });
}
