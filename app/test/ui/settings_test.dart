import 'dart:io';

import 'package:dental_trait_recorder/data/model.dart';
import 'package:dental_trait_recorder/ui/entry/entry_screen.dart';
import 'package:dental_trait_recorder/ui/settings_tab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/ui_harness.dart';

void main() {
  final h = Harness();
  setUp(h.setUp);
  tearDown(h.tearDown);

  testWidgets('deleting a used label says how many values go', (tester) async {
    await tester.runAsync(() async {
      await h.store.addUnit(UnitKind.individual, 'UE-1', labels: {'site': 'North'});
      await h.store.addUnit(UnitKind.individual, 'UE-2', labels: {'site': 'South'});
    });
    await h.pump(tester, const Scaffold(body: SettingsTab()));
    await tapKey(tester, 'delete-label-site');
    await settle(tester);
    expect(find.text('This removes values from 2 units/teeth. Delete?'), findsOneWidget);
    await tapFinder(tester, find.text('Delete'));
    await settle(tester);
    final names = await tester.runAsync(() async => (await h.store.labels()).map((l) => l.id).toList());
    expect(names, ['wear']);
  });

  testWidgets('switching off Carabelli hides it in the entry form', (tester) async {
    await h.pump(tester, const Scaffold(body: SettingsTab()));
    await tapKey(tester, 'active-carabelli');
    await settle(tester);
    expect(h.store.isActive('carabelli'), isFalse);
    expect(h.store.isActive('hypocone'), isTrue);

    await h.pump(tester, const EntryScreen());
    await tapKey(tester, 'jaw-upper');
    await tapKey(tester, 'side-right');
    await tapKey(tester, 'type-m1');
    expect(find.text('Hypocone'), findsOneWidget);
    expect(find.text("Carabelli's trait"), findsNothing);
  });

  testWidgets('Back up now adds a backup that can be restored', (tester) async {
    await h.pump(tester, const Scaffold(body: SettingsTab()));
    expect(find.text('No backups yet.'), findsOneWidget);
    await tapFinder(tester, find.text('Back up now'));
    await waitFor(tester, () => find.text('Restore').evaluate().isNotEmpty);
    expect(find.text('No backups yet.'), findsNothing);
    expect(find.text('Restore'), findsOneWidget);
    await tapFinder(tester, find.text('Restore'));
    await waitFor(tester, () => find.textContaining('Restored as').evaluate().isNotEmpty);
    expect(h.dir.listSync().whereType<File>().where((f) => f.path.contains('(restored')), hasLength(1));
  });
}
