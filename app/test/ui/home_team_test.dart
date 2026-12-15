import 'dart:io';

import 'package:dental_trait_recorder/cloud/cloud_connection.dart';
import 'package:dental_trait_recorder/cloud/records.dart';
import 'package:dental_trait_recorder/data/model.dart';
import 'package:dental_trait_recorder/state/cloud_providers.dart';
import 'package:dental_trait_recorder/state/providers.dart';
import 'package:dental_trait_recorder/ui/home_screen.dart';
import 'package:dental_trait_recorder/ui/new_project_screen.dart';
import 'package:dental_trait_recorder/ui/theme.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_auth.dart';
import '../support/fake_cloud_api.dart';
import '../support/ui_harness.dart' show settle, waitFor, tapKey, testCatalog;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  const conn = CloudConnection(url: 'https://abc.supabase.co', anonKey: 'sb_publishable_xyz');
  late Directory dir;
  late FakeServer server;
  late FakeCloudApi api;
  late FakeAuth auth;
  late ProviderContainer container;

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('dtr_home_team');
    SharedPreferences.setMockInitialValues({'observer': 'AE', 'backup_daily': false, 'tips_on': false});
    server = FakeServer();
    api = FakeCloudApi(server, 'ana@uni.edu');
    auth = FakeAuth();
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Future<void> pump(WidgetTester tester, Widget home, {bool connected = true}) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    container = ProviderContainer(overrides: [
      projectsDirProvider.overrideWith((ref) async => dir),
      catalogProvider.overrideWith((ref) async => testCatalog),
      if (connected) ...[
        runtimeCloudProvider.overrideWith(() => RuntimeCloudNotifier(const RuntimeCloud(conn, null))),
        authServiceProvider.overrideWithValue(auth),
        cloudApiProvider.overrideWithValue(api),
      ],
    ]);
    addTearDown(container.dispose);
    addTearDown(() async {
      // Runs before the container is disposed (tear-downs run last-registered first).
      final s = container.read(storeProvider);
      container.read(storeProvider.notifier).set(null);
      await container.read(storeProvider.notifier).runCloseHooks();
      await s?.close();
    });
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(theme: buildTheme(Brightness.light), home: home),
    ));
    await settle(tester);
  }

  /// Closes the open project inside the test, so the sync engine's timer stops before the tree goes.
  Future<void> closeOpen(WidgetTester tester) async {
    final s = container.read(storeProvider);
    container.read(storeProvider.notifier).set(null);
    await tester.pump();
    await tester.runAsync(() async => s?.close());
  }

  testWidgets('not connected: Connect to a team, and no team list', (tester) async {
    await pump(tester, const HomeScreen(), connected: false);
    expect(find.byKey(const Key('connect-team')), findsOneWidget);
    expect(find.text('Team projects'), findsNothing);
  });

  testWidgets('connected but signed out: a Sign in button', (tester) async {
    await pump(tester, const HomeScreen());
    expect(find.byKey(const Key('sign-in')), findsOneWidget);
    expect(find.text('Team projects'), findsNothing);
  });

  testWidgets('signed in: team projects are listed and open as a linked copy', (tester) async {
    await tester.runAsync(() async {
      await api.createProject(const ProjectDef(id: 'p1', name: 'Pottery Hill', labels: [], activeTraits: {}, version: 0));
      await api.pushUnit(
          'p1',
          UnitRecord(
              unit: const Unit(id: 'u1', kind: UnitKind.individual, code: 'UE-1'),
              createdBy: 'XY', createdAt: DateTime.utc(2026), modifiedAt: DateTime.utc(2026), version: 1,
              deleted: false),
          baseVersion: 0);
      await auth.signIn('ana@uni.edu', auth.password);
    });
    await pump(tester, const HomeScreen());
    await waitFor(tester, () => find.text('Pottery Hill').evaluate().isNotEmpty);
    expect(find.text('Team projects'), findsOneWidget);
    await tester.tap(find.text('Pottery Hill'));
    await waitFor(tester, () => find.text('UE-1').evaluate().isNotEmpty);
    final store = container.read(storeProvider)!;
    expect(store.cloudId, 'p1');
    expect(store.file.path, contains('${Platform.pathSeparator}Team${Platform.pathSeparator}abc.supabase.co'));
    await closeOpen(tester);
  });

  testWidgets('first open while offline explains why', (tester) async {
    await tester.runAsync(() async {
      await api.createProject(const ProjectDef(id: 'p1', name: 'Pottery Hill', labels: [], activeTraits: {}, version: 0));
      await auth.signIn('ana@uni.edu', auth.password);
    });
    await pump(tester, const HomeScreen());
    await waitFor(tester, () => find.text('Pottery Hill').evaluate().isNotEmpty);
    api.offline = true;
    await tester.tap(find.text('Pottery Hill'));
    await waitFor(tester, () => find.byType(SnackBar).evaluate().isNotEmpty);
    expect(find.text("You're offline. Connect to the internet to open this project for the first time."),
        findsOneWidget);
  });

  testWidgets('a new project can be created on the team server', (tester) async {
    await tester.runAsync(() => auth.signIn('ana@uni.edu', auth.password));
    await pump(tester, const NewProjectScreen());
    await tester.enterText(find.byKey(const Key('project-name')), 'Necropolis');
    await tapKey(tester, 'where-team server (abc.supabase.co)');
    await tester.scrollUntilVisible(find.text('Create'), 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Create'));
    await waitFor(tester, () => server.defs.isNotEmpty && container.read(storeProvider) != null);
    final store = container.read(storeProvider)!;
    expect(server.defs[store.projectId]!.name, 'Necropolis');
    expect(server.members[store.projectId], {'ana@uni.edu': 'owner'});
    expect(store.cloudId, store.projectId);
    await closeOpen(tester);
  });

  testWidgets('without a team server the wizard has no Where choice', (tester) async {
    await pump(tester, const NewProjectScreen(), connected: false);
    expect(find.text('Where'), findsNothing);
  });
}
