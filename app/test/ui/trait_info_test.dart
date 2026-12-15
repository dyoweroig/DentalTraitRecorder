import 'dart:io';

import 'package:dental_trait_recorder/catalog/catalog.dart';
import 'package:dental_trait_recorder/ui/theme.dart';
import 'package:dental_trait_recorder/ui/trait_info.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final catalog = Catalog.fromJson(File('assets/traits/traits.json').readAsStringSync());

  testWidgets('hypocone info shows grades, breakpoints and source, and returns a picked code', (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Object? picked = 'none';
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(Brightness.light),
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => picked = await showTraitInfo(context, catalog.byId('hypocone')),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Hypocone'), findsWidgets);
    expect(find.text('Observed on UM1, UM2, UM3 · key tooth UM2 · occlusal view'), findsOneWidget);
    expect(find.text('4 = 3.5'), findsOneWidget);
    expect(find.text('Still reduced, but moderate rather than slight.'), findsOneWidget);
    expect(find.textContaining('UM2: 3, 4, 5, 6'), findsOneWidget);
    expect(find.textContaining('You choose the breakpoint in the Excel file'), findsOneWidget);
    expect(find.textContaining('Source:'), findsOneWidget);

    await tester.tap(find.text('4 = 3.5'));
    await tester.pumpAndSettle();
    expect(picked, 4);
  });

  testWidgets('individual traits say where they are scored', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => showTraitInfo(context, catalog.byId('rocker_jaw')),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Scored on the individual'), findsOneWidget);
    expect(find.textContaining('Irish et al. (2020): 1, 2'), findsOneWidget);
  });
}
