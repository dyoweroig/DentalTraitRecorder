import 'dart:io';

import 'package:dental_trait_recorder/catalog/catalog.dart';
import 'package:dental_trait_recorder/catalog/teeth.dart';
import 'package:dental_trait_recorder/data/local_store.dart';
import 'package:dental_trait_recorder/data/model.dart';
import 'package:dental_trait_recorder/state/providers.dart';
import 'package:dental_trait_recorder/ui/entry/entry_screen.dart';
import 'package:dental_trait_recorder/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final catalog = Catalog.fromJson(File('assets/traits/traits.json').readAsStringSync());
  late Directory dir;
  late LocalStore store;

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('dtr_entry');
    store = await LocalStore.create(File('${dir.path}/p.sqlite'), name: 'P', observer: 'AE', labels: const [
      LabelDef(id: 'site', name: 'Site', level: LabelLevel.individual),
      LabelDef(id: 'wear', name: 'Wear', level: LabelLevel.tooth, kind: LabelKind.choice, options: ['1', '2', '3']),
    ]);
  });

  tearDown(() async {
    await store.close();
    dir.deleteSync(recursive: true);
  });

  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, {Size size = const Size(1400, 900), Unit? unit, Tooth? tooth}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        storeProvider.overrideWith(() => _Open(store)),
        catalogProvider.overrideWith((ref) async => catalog),
      ],
      child: MaterialApp(theme: buildTheme(Brightness.light), home: EntryScreen(unit: unit, tooth: tooth)),
    ));
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Future<void> key(WidgetTester tester, String k) => tap(tester, find.byKey(Key(k)));

  Future<void> newUpperRightI1(WidgetTester tester) async {
    await key(tester, 'unit-mode-new individual');
    await tester.enterText(find.byKey(const Key('unit-code')), 'UE-9');
    await key(tester, 'jaw-upper');
    await key(tester, 'side-right');
    await key(tester, 'type-i1');
  }

  Future<List<Tooth>> teeth(WidgetTester tester) async =>
      (await tester.runAsync(() async => store.allTeeth()))!;

  testWidgets('upper right I1 shows its traits and saves a grade', (tester) async {
    await open(tester);
    await newUpperRightI1(tester);
    expect(find.text('Winging'), findsOneWidget);
    expect(find.text('Shoveling'), findsOneWidget);
    expect(find.text('Protostylid'), findsNothing);
    expect(find.textContaining('FDI'), findsNothing);

    await key(tester, 'grade-shoveling-3');
    await key(tester, 'label-wear-2');
    await key(tester, 'save');
    await settle(tester);
    final t = (await teeth(tester)).single;
    expect(t.scores, {'shoveling': 3});
    expect(t.labels, {'wear': '2'});
    final u = await tester.runAsync(() => store.unitById(t.unitId));
    expect(u!.code, 'UE-9');
  });

  testWidgets('No trait observable fills the unscored traits', (tester) async {
    await open(tester);
    await newUpperRightI1(tester);
    await key(tester, 'grade-shoveling-3');
    await key(tester, 'no-trait-observable');
    await key(tester, 'save');
    await settle(tester);
    final scores = (await teeth(tester)).single.scores;
    expect(scores['shoveling'], 3);
    final others = catalog.traitsFor(Dentition.permanent, Jaw.upper, ToothType.i1)
        .where((t) => t.level == TraitLevel.tooth && t.id != 'shoveling');
    expect(others, isNotEmpty);
    for (final t in others) {
      expect(scores[t.id], notObservable, reason: t.id);
    }
  });

  testWidgets('jaw unknown warns under traits found in both jaws', (tester) async {
    await open(tester);
    await key(tester, 'jaw-unknown');
    await key(tester, 'side-right');
    await key(tester, 'type-m1');
    expect(find.text('Enamel extension'), findsOneWidget);
    expect(find.text('Jaw unknown: this score will not count in individual totals.'), findsWidgets);
  });

  testWidgets('deciduous teeth have no trait rows', (tester) async {
    await open(tester);
    await key(tester, 'dentition-deciduous');
    await key(tester, 'jaw-upper');
    await key(tester, 'side-right');
    await key(tester, 'type-dm2');
    expect(find.byKey(const Key('no-trait-observable')), findsNothing);
    expect(find.text('No ASUDAS traits are scored on deciduous teeth.'), findsOneWidget);
  });

  testWidgets('Save & next tooth keeps the unit and clears the tooth', (tester) async {
    await open(tester);
    await newUpperRightI1(tester);
    await key(tester, 'grade-shoveling-2');
    await tap(tester, find.text('Save & next tooth of UE-9'));
    await settle(tester);
    expect(find.text('UE-9'), findsWidgets);
    expect(find.text('Shoveling'), findsNothing);
    await key(tester, 'jaw-upper');
    await key(tester, 'side-left');
    await key(tester, 'type-i1');
    await key(tester, 'grade-shoveling-3');
    await key(tester, 'save');
    await settle(tester);
    final all = await teeth(tester);
    expect(all, hasLength(2));
    expect(all.map((t) => t.unitId).toSet(), hasLength(1));
  });

  testWidgets('a second UM1 right asks before saving', (tester) async {
    final u = (await tester.runAsync(() => store.addUnit(UnitKind.individual, 'UE-3')))!;
    await tester.runAsync(() => store.addTooth(Tooth(
        id: '', unitId: u.id, dentition: Dentition.permanent, jaw: Jaw.upper, side: Side.right, type: ToothType.m1)));
    await open(tester, unit: u);
    await key(tester, 'jaw-upper');
    await key(tester, 'side-right');
    await key(tester, 'type-m1');
    await key(tester, 'save');
    await settle(tester);
    expect(find.text('This individual already has a UM1 right. Save anyway?'), findsOneWidget);
    await tap(tester, find.text('Save anyway'));
    await settle(tester);
    expect(await teeth(tester), hasLength(2));
  });

  testWidgets('editing a saved tooth changes it in place', (tester) async {
    final (u, t) = (await tester.runAsync(() async {
      final u = await store.addUnit(UnitKind.individual, 'UE-4');
      final t = await store.addTooth(Tooth(
          id: '', unitId: u.id, dentition: Dentition.permanent, jaw: Jaw.upper, side: Side.right, type: ToothType.i1,
          scores: const {'shoveling': 2}));
      return (u, t);
    }))!;
    await open(tester, unit: u, tooth: t);
    expect(find.text('Edit UI1 right of UE-4'), findsOneWidget);
    expect(find.textContaining('Save & next'), findsNothing);
    await key(tester, 'grade-shoveling-4');
    await key(tester, 'save');
    await settle(tester);
    final all = await teeth(tester);
    expect(all, hasLength(1));
    expect(all.single.id, t.id);
    expect(all.single.scores, {'shoveling': 4});
  });

  testWidgets('narrow screens stack the steps', (tester) async {
    await open(tester, size: const Size(400, 800));
    await newUpperRightI1(tester);
    expect(tester.takeException(), isNull);
    final tooth = tester.getTopLeft(find.text('Tooth'));
    final traits = tester.getTopLeft(find.text('Traits'));
    expect(traits.dy, greaterThan(tooth.dy));
    expect(traits.dx, tooth.dx);
  });
  testWidgets('editing a tooth keeps the scores of traits switched off', (tester) async {
    final (u, t) = (await tester.runAsync(() async {
      final u = await store.addUnit(UnitKind.individual, 'UE-5');
      final t = await store.addTooth(Tooth(
          id: '', unitId: u.id, dentition: Dentition.permanent, jaw: Jaw.upper, side: Side.right, type: ToothType.m1,
          scores: const {'carabelli': 3, 'hypocone': 4}));
      await store.setActiveTraits({'hypocone'});
      return (u, t);
    }))!;
    await open(tester, unit: u, tooth: t);
    expect(find.text("Carabelli's trait"), findsNothing);
    await key(tester, 'grade-hypocone-5');
    await key(tester, 'save');
    await settle(tester);
    expect((await teeth(tester)).single.scores, {'carabelli': 3, 'hypocone': 5});
  });
}

class _Open extends CurrentStore {
  _Open(this.store);
  final LocalStore store;

  @override
  LocalStore? build() => store;
}
