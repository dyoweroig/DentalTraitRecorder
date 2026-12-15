import 'package:dental_trait_recorder/catalog/teeth.dart';
import 'package:dental_trait_recorder/cloud/cloud_connection.dart';
import 'package:dental_trait_recorder/cloud/records.dart';
import 'package:dental_trait_recorder/data/model.dart';
import 'package:dental_trait_recorder/state/cloud_providers.dart';
import 'package:dental_trait_recorder/ui/workspace_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_auth.dart';
import '../support/fake_cloud_api.dart';
import '../support/ui_harness.dart';

void main() {
  const conn = CloudConnection(url: 'https://abc.supabase.co', anonKey: 'sb_publishable_xyz');
  const p = 'p1';
  final h = Harness();
  late FakeServer server;
  late FakeCloudApi owner, me;
  late FakeAuth auth;

  setUp(() async {
    await h.setUp();
    server = FakeServer();
    owner = FakeCloudApi(server, 'owner@uni.edu');
    auth = FakeAuth();
  });
  tearDown(h.tearDown);

  UnitRecord theirs(String id, String code, {UnitKind kind = UnitKind.individual}) => UnitRecord(
      unit: Unit(id: id, kind: kind, code: code),
      createdBy: 'XY', createdAt: DateTime.utc(2026), modifiedAt: DateTime.utc(2026), version: 1, deleted: false);

  /// The harness project linked to a team project where the signed-in user has [role].
  Future<void> team(WidgetTester tester, String role) async {
    await tester.runAsync(() async {
      await owner.createProject(ProjectDef(id: p, name: 'P', labels: await h.store.labels(), activeTraits: {}, version: 0));
      if (role != 'owner') await owner.setMember(p, 'me@uni.edu', role);
      await h.store.linkToCloud(p, conn.url);
      await auth.signIn(role == 'owner' ? 'owner@uni.edu' : 'me@uni.edu', auth.password);
    });
    me = role == 'owner' ? owner : FakeCloudApi(server, 'me@uni.edu');
  }

  Future<void> pump(WidgetTester tester) => h.pump(tester, const WorkspaceScreen(), overrides: [
        runtimeCloudProvider.overrideWith(() => RuntimeCloudNotifier(const RuntimeCloud(conn, null))),
        authServiceProvider.overrideWithValue(auth),
        cloudApiProvider.overrideWithValue(me),
      ]);

  /// Starts a sync round and pumps until it is done. (The round runs in the test's fake zone, so it must
  /// be pumped, not awaited from runAsync.)
  Future<void> syncNow(WidgetTester tester) async {
    final c = ProviderScope.containerOf(tester.element(find.byType(WorkspaceScreen)));
    var done = false;
    c.read(syncEngineProvider)!.syncNow().whenComplete(() => done = true);
    await waitFor(tester, () => done);
  }

  testWidgets('the chip shows pending changes offline, and Synced once they are up', (tester) async {
    await team(tester, 'owner');
    await tester.runAsync(() => h.store.addUnit(UnitKind.individual, 'UE-1'));
    me.offline = true;
    await pump(tester);
    await waitFor(tester, () => find.text('Offline · 1 pending').evaluate().isNotEmpty);
    expect(find.text('Offline · 1 pending'), findsOneWidget);
    me.offline = false;
    await syncNow(tester);
    expect(find.text('Synced'), findsOneWidget);
    expect(server.liveUnits(p), hasLength(1));
  });

  testWidgets('the same tooth changed twice: the dialog shows the label that differs', (tester) async {
    await team(tester, 'owner');
    final t = DateTime.utc(2026);
    await tester.runAsync(() async {
      final u = await h.store.addUnit(UnitKind.individual, 'UE-1');
      final mine = await h.store.addTooth(Tooth(
          id: '', unitId: u.id, dentition: Dentition.permanent, jaw: Jaw.upper, side: Side.left, type: ToothType.m2,
          labels: const {'wear': '3'}));
      final theirs = ToothRecord(
          tooth: mine.copyWith(labels: {'wear': '1'}),
          createdBy: 'XY', createdAt: t, modifiedAt: t, version: 2, deleted: false);
      await h.store.addConflict('tooth', mine.id, 'edited', theirs.toJson());
    });
    me.offline = true;
    await pump(tester);
    await waitFor(tester, () => find.text('1 conflict').evaluate().isNotEmpty);
    await tester.tap(find.text('1 conflict'));
    await settle(tester);
    expect(find.text('UE-1 UM2 left was changed here and on another device.'), findsOneWidget);
    expect(find.text('Wear'), findsOneWidget);
    expect(find.text('This device: 3'), findsOneWidget);
    expect(find.text('Team server: 1'), findsOneWidget);
    expect(find.textContaining('no scores'), findsNothing);
  });

  testWidgets('a taken ID: the dialog offers merge and rename, and merge leaves one unit', (tester) async {
    await team(tester, 'owner');
    await tester.runAsync(() async {
      await owner.pushUnit(p, theirs('t1', 'UE-104'), baseVersion: 0);
      await h.store.addUnit(UnitKind.individual, 'UE-104');
    });
    await pump(tester);
    await waitFor(tester, () => find.text('1 conflict').evaluate().isNotEmpty);
    await tester.tap(find.text('1 conflict'));
    await tester.pumpAndSettle();
    expect(find.text('UE-104 already exists on the team server.'), findsOneWidget);
    expect(find.text('Rename mine'), findsOneWidget);
    await tester.tap(find.text('Merge into it'));
    await waitFor(tester, () => find.text('1 conflict').evaluate().isEmpty);
    await syncNow(tester);
    expect(find.widgetWithText(ListTile, 'UE-104'), findsOneWidget);
    expect(server.liveUnits(p), hasLength(1));
  });

  testWidgets('a taken ID held by an isolated tooth: only Rename mine', (tester) async {
    await team(tester, 'owner');
    await tester.runAsync(() async {
      await owner.pushUnit(p, theirs('t1', 'D-1', kind: UnitKind.isolated), baseVersion: 0);
      await h.store.addUnit(UnitKind.individual, 'D-1');
    });
    await pump(tester);
    await waitFor(tester, () => find.text('1 conflict').evaluate().isNotEmpty);
    await tester.tap(find.text('1 conflict'));
    await tester.pumpAndSettle();
    expect(find.text('Merge into it'), findsNothing);
    await tester.enterText(find.byKey(const Key('rename-mine-field')), 'UE-9');
    await tester.tap(find.text('Rename mine'));
    await waitFor(tester, () => find.text('1 conflict').evaluate().isEmpty);
    await syncNow(tester);
    expect(server.liveUnits(p).map((u) => u.unit.code).toSet(), {'D-1', 'UE-9'});
  });

  testWidgets('a viewer sees no New entry and is told why', (tester) async {
    await team(tester, 'viewer');
    await pump(tester);
    await waitFor(tester, () => find.textContaining('You can view and export').evaluate().isNotEmpty);
    expect(find.text('New entry'), findsNothing);
    expect(find.text('You can view and export this project. Ask an owner for editor access to add or change teeth.'),
        findsOneWidget);
  });

  testWidgets('an editor cannot change labels or active traits', (tester) async {
    await team(tester, 'editor');
    await pump(tester);
    await waitFor(tester, () => find.text('Synced').evaluate().isNotEmpty);
    expect(find.text('New entry'), findsOneWidget);
    await tester.tap(find.text('Settings'));
    await settle(tester);
    expect(find.text('Add label'), findsNothing);
    expect(find.byKey(const Key('delete-label-site')), findsNothing);
    expect(find.text('Only owners change labels and active traits.'), findsOneWidget);
    expect(find.text('Members'), findsNothing);
  });

  testWidgets('an owner adds a member', (tester) async {
    await team(tester, 'owner');
    await pump(tester);
    await waitFor(tester, () => find.text('Synced').evaluate().isNotEmpty);
    await tester.tap(find.text('Settings'));
    await settle(tester);
    await tapFinder(tester, find.text('Members'));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('member-email')), 'Ana@Uni.edu');
    await tapKey(tester, 'member-role-editor');
    await tapKey(tester, 'member-add');
    await waitFor(tester, () => find.text('ana@uni.edu').evaluate().isNotEmpty);
    expect(server.members[p]!['ana@uni.edu'], 'editor');
  });

  testWidgets('an owner shares a local project with the team', (tester) async {
    await tester.runAsync(() async {
      await h.store.addUnit(UnitKind.individual, 'UE-1');
      await auth.signIn('owner@uni.edu', auth.password);
    });
    me = owner;
    await pump(tester);
    await tester.tap(find.text('Settings'));
    await settle(tester);
    await tapFinder(tester, find.text('Share with a team'));
    expect(find.text('Upload "P" to abc.supabase.co? Team members will see all its units and teeth.'),
        findsOneWidget);
    await tester.tap(find.text('Upload'));
    await waitFor(tester, () => find.text('Synced').evaluate().isNotEmpty);
    expect(server.liveUnits(h.store.projectId), hasLength(1));
    expect(h.store.cloudId, h.store.projectId);
  });
}
