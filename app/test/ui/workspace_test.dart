import 'package:dental_trait_recorder/data/model.dart';
import 'package:dental_trait_recorder/state/providers.dart';
import 'package:dental_trait_recorder/ui/workspace_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/ui_harness.dart';

void main() {
  final h = Harness();
  setUp(h.setUp);
  tearDown(h.tearDown);

  testWidgets('lists units and searches by ID', (tester) async {
    await tester.runAsync(() async {
      await h.store.addUnit(UnitKind.individual, 'UE-1');
      await h.store.addUnit(UnitKind.individual, 'UE-2');
    });
    await h.pump(tester, const WorkspaceScreen());
    expect(find.text('UE-1'), findsOneWidget);
    expect(find.text('UE-2'), findsOneWidget);
    expect(find.text('New entry'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('units-search')), 'UE-2');
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'UE-1'), findsNothing);
    expect(find.widgetWithText(ListTile, 'UE-2'), findsOneWidget);
  });

  testWidgets('filter chips by a choice label', (tester) async {
    await tester.runAsync(() async {
      await h.store.addUnit(UnitKind.individual, 'UE-1', labels: {'site': 'North'});
      await h.store.addUnit(UnitKind.individual, 'UE-2', labels: {'site': 'South'});
    });
    await h.pump(tester, const WorkspaceScreen());
    await tapKey(tester, 'filter-site-south');
    expect(find.text('UE-1'), findsNothing);
    expect(find.text('UE-2'), findsOneWidget);
  });

  testWidgets('Summary shows the counts', (tester) async {
    await h.pump(tester, const WorkspaceScreen());
    await tapFinder(tester, find.text('Summary'));
    await settle(tester);
    expect(find.text('Teeth with at least one scored trait'), findsOneWidget);
  });

  testWidgets('leaving the workspace closes the project', (tester) async {
    SharedPreferences.setMockInitialValues({'observer': 'AE', 'backup_daily': false, 'tips_on': false});
    await h.pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => const WorkspaceScreen())),
            child: const Text('go'),
          ),
        ));
    await tester.tap(find.text('go'));
    await settle(tester);
    final container = ProviderScope.containerOf(tester.element(find.byType(WorkspaceScreen)));
    await tester.pageBack();
    await settle(tester);
    expect(container.read(storeProvider), isNull);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    h.closedByApp = true;
  });
}
