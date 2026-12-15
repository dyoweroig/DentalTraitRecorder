import 'dart:io';

import 'package:dental_trait_recorder/catalog/catalog.dart';
import 'package:dental_trait_recorder/data/local_store.dart';
import 'package:dental_trait_recorder/data/model.dart';
import 'package:dental_trait_recorder/state/providers.dart';
import 'package:dental_trait_recorder/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

final testCatalog = Catalog.fromJson(File('assets/traits/traits.json').readAsStringSync());

/// A project in a temp folder, with a choice label Site and a tooth label Wear.
class Harness {
  late Directory dir;
  late LocalStore store;

  Future<void> setUp() async {
    dir = Directory.systemTemp.createTempSync('dtr_ui');
    SharedPreferences.setMockInitialValues({'observer': 'AE', 'tips_on': false});
    store = await LocalStore.create(File('${dir.path}/p.sqlite'), name: 'P', observer: 'AE', labels: const [
      LabelDef(id: 'site', name: 'Site', level: LabelLevel.individual, kind: LabelKind.choice, options: ['North', 'South']),
      LabelDef(id: 'wear', name: 'Wear', level: LabelLevel.tooth, kind: LabelKind.choice, options: ['1', '2', '3']),
    ]);
  }

  /// Set by tests in which the app itself closes the project.
  bool closedByApp = false;

  Future<void> tearDown() async {
    if (!closedByApp) await store.close();
    closedByApp = false;
    dir.deleteSync(recursive: true);
  }

  Future<void> pump(WidgetTester tester, Widget home,
      {Size size = const Size(1400, 900), List<Override> overrides = const []}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        storeProvider.overrideWith(() => OpenStore(store)),
        catalogProvider.overrideWith((ref) async => testCatalog),
        projectsDirProvider.overrideWith((ref) async => dir),
        ...overrides,
      ],
      child: MaterialApp(theme: buildTheme(Brightness.light), home: home),
    ));
    await settle(tester);
  }
}

Future<void> settle(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
  await tester.pumpAndSettle();
}

/// Lets real I/O run until [done] holds (at most about 10 s).
Future<void> waitFor(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 50 && !done(); i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

Future<void> tapFinder(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Future<void> tapKey(WidgetTester tester, String k) => tapFinder(tester, find.byKey(Key(k)));

/// A [CurrentStore] that starts with [store] open.
class OpenStore extends CurrentStore {
  OpenStore(this.store);
  final LocalStore store;

  @override
  LocalStore? build() => store;
}
