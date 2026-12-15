import 'dart:async';

import 'package:dental_trait_recorder/catalog/teeth.dart';
import 'package:dental_trait_recorder/data/model.dart';
import 'package:dental_trait_recorder/state/cloud_providers.dart';
import 'package:dental_trait_recorder/ui/unit_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/ui_harness.dart';

void main() {
  final h = Harness();
  setUp(h.setUp);
  tearDown(h.tearDown);

  testWidgets('renaming to an existing ID is refused', (tester) async {
    final u = (await tester.runAsync(() async {
      await h.store.addUnit(UnitKind.individual, 'UE-2');
      return h.store.addUnit(UnitKind.individual, 'UE-1');
    }))!;
    await h.pump(tester, UnitSheet(unitId: u.id));
    await tapFinder(tester, find.text('Rename'));
    await tester.enterText(find.byKey(const Key('rename-field')), 'UE-2');
    await tapKey(tester, 'rename-ok');
    await settle(tester);
    expect(find.text('ID already used'), findsOneWidget);
  });

  testWidgets('scores an individual-level trait and lists teeth', (tester) async {
    final u = (await tester.runAsync(() async {
      final u = await h.store.addUnit(UnitKind.individual, 'UE-1');
      await h.store.addTooth(Tooth(
          id: '', unitId: u.id, dentition: Dentition.permanent, jaw: Jaw.upper, side: Side.left, type: ToothType.m1));
      return u;
    }))!;
    await h.pump(tester, UnitSheet(unitId: u.id));
    expect(find.text('UM1 left'), findsOneWidget);
    await tapKey(tester, 'grade-palatine_torus-2');
    await settle(tester);
    final saved = await tester.runAsync(() => h.store.unitById(u.id));
    expect(saved!.scores['palatine_torus'], 2);
  });

  testWidgets('records a congenitally absent tooth', (tester) async {
    final u = (await tester.runAsync(() => h.store.addUnit(UnitKind.individual, 'UE-1')))!;
    await h.pump(tester, UnitSheet(unitId: u.id));
    await tapKey(tester, 'add-absent');
    await tapKey(tester, 'absent-jaw-upper');
    await tapKey(tester, 'absent-side-right');
    await tapKey(tester, 'absent-type-m3');
    await tapKey(tester, 'absent-ok');
    await settle(tester);
    final saved = await tester.runAsync(() => h.store.unitById(u.id));
    expect(saved!.absent, [const AbsentTooth(Jaw.upper, Side.right, ToothType.m3)]);
    expect(find.text('UM3 R'), findsOneWidget);
  });

  testWidgets('a team unit cannot be changed until the role is known; a local one can at once', (tester) async {
    final u = (await tester.runAsync(() => h.store.addUnit(UnitKind.individual, 'UE-1')))!;
    final never = editAccessProvider.overrideWith((ref) => Completer<EditAccess>().future);
    await h.pump(tester, UnitSheet(unitId: u.id), overrides: [never]);
    expect(find.text('Rename'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() => h.store.linkToCloud('p1', 'https://x.supabase.co'));
    await h.pump(tester, UnitSheet(unitId: u.id), overrides: [never]);
    expect(find.text('UE-1'), findsOneWidget);
    expect(find.text('Rename'), findsNothing);
    expect(find.text('Delete'), findsNothing);
  });

  testWidgets('moving a tooth the individual already has asks first', (tester) async {
    const um1 = Tooth(id: '', unitId: '', dentition: Dentition.permanent, jaw: Jaw.upper, side: Side.right,
        type: ToothType.m1);
    final (iso, ind) = (await tester.runAsync(() async {
      final iso = await h.store.addUnit(UnitKind.isolated, 'D-1');
      final ind = await h.store.addUnit(UnitKind.individual, 'UE-104');
      await h.store.addTooth(um1.copyWith(unitId: iso.id));
      await h.store.addTooth(um1.copyWith(unitId: ind.id));
      return (iso, ind);
    }))!;
    Future<int> teeth() async => (await tester.runAsync(() => h.store.teethOf(ind.id)))!.length;
    await h.pump(tester, UnitSheet(unitId: iso.id));
    await tapFinder(tester, find.text('Move into an individual…'));
    await settle(tester);
    await tapFinder(tester, find.text('UE-104'));
    await settle(tester);
    await tapFinder(tester, find.text('Move'));
    await settle(tester);
    expect(find.text('UE-104 already has a UM1 right. Move it anyway?'), findsOneWidget);
    expect(await teeth(), 1);
    await tapFinder(tester, find.text('Move anyway'));
    await settle(tester);
    expect(await teeth(), 2);
  });
}
