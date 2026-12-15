import 'dart:io';

import 'package:dental_trait_recorder/cloud/cloud_connection.dart';
import 'package:dental_trait_recorder/cloud/records.dart';
import 'package:dental_trait_recorder/data/default_labels.dart';
import 'package:dental_trait_recorder/data/model.dart';
import 'package:dental_trait_recorder/platform.dart';
import 'package:dental_trait_recorder/state/cloud_providers.dart';
import 'package:dental_trait_recorder/ui/entry/entry_screen.dart';
import 'package:dental_trait_recorder/ui/export_dialog.dart';
import 'package:dental_trait_recorder/ui/home_screen.dart';
import 'package:dental_trait_recorder/ui/unit_sheet.dart';
import 'package:dental_trait_recorder/ui/workspace_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_auth.dart';
import '../support/fake_cloud_api.dart';
import '../support/ui_harness.dart';

void main() {
  const conn = CloudConnection(url: 'https://abc.supabase.co', anonKey: 'sb_publishable_xyz');
  const phone = Size(390, 844);
  const p = 'p1';
  final h = Harness();
  late FakeServer server;
  late FakeCloudApi api;
  late FakeAuth auth;

  setUp(() async {
    await h.setUp();
    debugOverrideMobile = true;
    server = FakeServer();
    api = FakeCloudApi(server, 'me@uni.edu');
    auth = FakeAuth();
  });
  tearDown(() async {
    debugOverrideMobile = null;
    await h.tearDown();
  });

  /// The harness project as this phone's copy of a team project where the user has [role].
  Future<void> team(WidgetTester tester, {String role = 'editor'}) async {
    await tester.runAsync(() async {
      final owner = FakeCloudApi(server, 'owner@uni.edu');
      await owner.createProject(ProjectDef(id: p, name: 'P', labels: await h.store.labels(), activeTraits: {}, version: 0));
      await owner.setMember(p, 'me@uni.edu', role);
      await h.store.linkToCloud(p, conn.url);
      await auth.signIn('me@uni.edu', auth.password);
    });
  }

  List<Override> cloud({bool connected = true}) => [
        if (connected) runtimeCloudProvider.overrideWith(() => RuntimeCloudNotifier(const RuntimeCloud(conn, null))),
        authServiceProvider.overrideWithValue(connected ? auth : null),
        cloudApiProvider.overrideWithValue(connected ? api : null),
      ];

  Future<void> pump(WidgetTester tester, Widget home, {List<Override> extra = const [], bool connected = true}) =>
      h.pump(tester, home, size: phone, overrides: [...cloud(connected: connected), ...extra]);

  Future<void> key(WidgetTester tester, String k) => tapKey(tester, k);

  Future<void> fillUpperRightI1(WidgetTester tester) async {
    await key(tester, 'unit-mode-new individual');
    await tester.enterText(find.byKey(const Key('unit-code')), 'UE-9');
    await key(tester, 'jaw-upper');
    await key(tester, 'side-right');
    await key(tester, 'type-i1');
    await key(tester, 'grade-shoveling-3');
  }

  testWidgets('not connected: only Connect to a team', (tester) async {
    await pump(tester, const HomeScreen(), connected: false);
    expect(find.byKey(const Key('connect-team')), findsOneWidget);
    expect(find.text('New project'), findsNothing);
    expect(find.text('Open project…'), findsNothing);
    expect(find.text('Recent projects'), findsNothing);
  });

  testWidgets('signed out: only Sign in, never New project', (tester) async {
    await pump(tester, const HomeScreen());
    expect(find.byKey(const Key('sign-in')), findsOneWidget);
    expect(find.text('New project'), findsNothing);
  });

  testWidgets('a save after the connection dropped is refused and nothing is half saved', (tester) async {
    await team(tester);
    await pump(tester, const EntryScreen());
    await fillUpperRightI1(tester);
    api.offline = true;
    await key(tester, 'save');
    await waitFor(tester, () => find.byType(SnackBar).evaluate().isNotEmpty);
    expect(find.text("You're offline. Saving needs a connection."), findsOneWidget);
    expect(await tester.runAsync(() => h.store.units()), isEmpty);
    expect(await tester.runAsync(() => h.store.allTeeth()), isEmpty);
    expect(await tester.runAsync(() => h.store.pendingUnits()), isEmpty);
  });

  testWidgets('a save that reached the phone but not the server says so', (tester) async {
    await team(tester);
    await pump(tester, const WorkspaceScreen());
    await waitFor(tester, () => find.text('Synced').evaluate().isNotEmpty);
    await tester.tap(find.text('New entry'));
    await settle(tester);
    await fillUpperRightI1(tester);
    // The check before saving goes through; the upload right after it does not.
    api.offlineAfter = api.calls + 1;
    await key(tester, 'save');
    await waitFor(tester, () => find.text("Saved on this phone. It will upload when you're back online.")
        .evaluate()
        .isNotEmpty);
    expect(find.text("Saved on this phone. It will upload when you're back online."), findsOneWidget);
    await waitFor(tester, () => find.byType(EntryScreen).evaluate().isEmpty);
    expect(find.text('Offline · 2 pending'), findsOneWidget);
    expect(find.text("You're offline. You can browse, but saving needs a connection."), findsOneWidget);
  });

  testWidgets('a save the server refuses is not covered by "Saved"', (tester) async {
    await team(tester);
    await pump(tester, const WorkspaceScreen());
    await waitFor(tester, () => find.text('Synced').evaluate().isNotEmpty);
    await tester.tap(find.text('New entry'));
    await settle(tester);
    await fillUpperRightI1(tester);
    api.refusePushes = 'You do not have permission for this project';
    await key(tester, 'save');
    await waitFor(tester, () => find.byType(SnackBar).evaluate().isNotEmpty);
    expect(find.textContaining('the server did not take it yet'), findsOneWidget);
    expect(find.textContaining('Saved UI1'), findsNothing);
  });

  testWidgets('a viewer on the phone has no New entry', (tester) async {
    await team(tester, role: 'viewer');
    await pump(tester, const WorkspaceScreen());
    await waitFor(tester, () => find.textContaining('You can view and export').evaluate().isNotEmpty);
    expect(find.text('New entry'), findsNothing);
  });

  testWidgets('the phone shows no backups, members or settings editing', (tester) async {
    await team(tester, role: 'owner');
    await pump(tester, const WorkspaceScreen());
    await waitFor(tester, () => find.text('Synced').evaluate().isNotEmpty);
    await tester.tap(find.text('Settings'));
    await settle(tester);
    expect(find.text('Backups'), findsNothing);
    expect(find.text('Members'), findsNothing);
    expect(find.text('Add label'), findsNothing);
  });

  group('searching a team project with every usual label', () {
    Future<void> search(WidgetTester tester, Size size, {double keyboard = 0}) async {
      SharedPreferences.setMockInitialValues({'observer': 'AE', 'backup_daily': false}); // tips on
      await tester.runAsync(() async {
        for (final l in defaultLabels()) {
          await h.store.saveLabel(l);
        }
        for (var i = 1; i < 30; i++) {
          await h.store.addUnit(UnitKind.individual, 'UE-$i');
        }
      });
      await team(tester);
      await h.pump(tester, const WorkspaceScreen(), size: size, overrides: cloud());
      await waitFor(tester, () => find.text('Synced').evaluate().isNotEmpty);
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('units-search')), 'UE-27');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final row = find.widgetWithText(ListTile, 'UE-27');
      expect(tester.getRect(row).bottom, lessThanOrEqualTo(size.height - keyboard));
    }

    testWidgets('with the keyboard open', (tester) => search(tester, phone, keyboard: 300));
    testWidgets('in landscape', (tester) => search(tester, const Size(844, 390)));

    testWidgets('the filters open from a button', (tester) async {
      await search(tester, phone);
      await tester.enterText(find.byKey(const Key('units-search')), '');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('filter-sex-f')), findsNothing);
      await key(tester, 'filters');
      await key(tester, 'filter-sex-f');
      expect(find.textContaining('0 of 29'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('long IDs and labels fit a narrow screen', (tester) async {
    late String id;
    await tester.runAsync(() async {
      id = (await h.store.addUnit(UnitKind.individual,
              'UE-2026-NECROPOLIS-NORTH-SECTOR-B-TRENCH-14-BURIAL-0042-INDIVIDUAL-A',
              labels: {'site': 'North'}))
          .id;
    });
    await pump(tester, UnitSheet(unitId: id), connected: false);
    expect(tester.takeException(), isNull);
  });

  testWidgets('export on the phone opens the share sheet with the workbook', (tester) async {
    String? shared;
    await tester.runAsync(() => h.store.addUnit(UnitKind.individual, 'UE-1'));
    await pump(tester, Builder(builder: (context) => Scaffold(body: Center(
        child: TextButton(onPressed: () => showExportDialog(context), child: const Text('go'))))),
        connected: false,
        extra: [
          shareFileProvider.overrideWithValue((path, subject) async => shared = path),
          exportDirProvider.overrideWith((ref) async => Directory('${h.dir.path}/tmp')..createSync()),
        ]);
    await tester.tap(find.text('go'));
    await settle(tester);
    await tester.tap(find.text('Export'));
    await waitFor(tester, () => shared != null);
    expect(shared, endsWith('.xlsx'));
    expect(File(shared!).existsSync(), isTrue);
  });
}
